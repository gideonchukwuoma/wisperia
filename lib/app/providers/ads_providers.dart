import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:logger/logger.dart';

import '../constants/app_ad_units.dart';
import 'preferences_provider.dart';

const _adFreeUntilKey = 'ad_free_until';

/// Ad readiness resolved from the consent flow, plus any active ad-free
/// break earned from a rewarded ad.
class AdsState {
  const AdsState({
    this.canRequestAds = false,
    this.privacyOptionsRequired = false,
    this.adFreeUntil,
  });

  /// Whether consent (UMP) allows ad requests and the SDK is initialized.
  final bool canRequestAds;

  /// Whether the user must be offered a way to revisit their consent choice
  /// (GDPR regions), surfaced as a Settings row.
  final bool privacyOptionsRequired;

  /// End of the rewarded ad-free break, or null when none is active.
  final DateTime? adFreeUntil;

  bool get isAdFree =>
      adFreeUntil != null && DateTime.now().isBefore(adFreeUntil!);

  /// Whether banners, native, interstitial and app open ads may show.
  bool get showAds => canRequestAds && !isAdFree;
}

/// Outcome of offering the rewarded ad-free break.
enum RewardedAdResult { earned, dismissed, unavailable }

final adsControllerProvider = NotifierProvider<AdsController, AdsState>(
  AdsController.new,
);

/// Owns the AdMob lifecycle: gathers consent (Google UMP, then App Tracking
/// Transparency on iOS), initializes the SDK, and serves the full-screen
/// formats: a frequency-capped interstitial, an app open ad on returning to
/// the app, and a rewarded ad that pauses all ads for [_adFreeDuration].
/// Banners and native ads read [AdsState.showAds] to know when to load.
class AdsController extends Notifier<AdsState> {
  /// Show an interstitial on every Nth registered action…
  static const _interstitialEvery = 2;

  /// …and never show two full-screen ads closer together than this.
  static const _fullScreenCooldown = Duration(minutes: 2);

  /// App open ads only show after the app was away at least this long, so
  /// quick trips (share sheet, notification shade) don't trigger one.
  static const _appOpenMinBackground = Duration(seconds: 30);

  /// Google expires app open ads after 4 hours.
  static const _appOpenMaxAge = Duration(hours: 4);

  static const _adFreeDuration = Duration(hours: 24);

  final _logger = Logger(printer: PrettyPrinter(methodCount: 0));

  bool _initializeStarted = false;
  int _actionCount = 0;
  DateTime? _lastFullScreenShownAt;
  bool _isShowingFullScreenAd = false;
  DateTime? _hiddenAt;
  Timer? _adFreeExpiryTimer;
  AppLifecycleListener? _lifecycleListener;

  InterstitialAd? _interstitial;
  bool _isLoadingInterstitial = false;
  RewardedAd? _rewarded;
  bool _isLoadingRewarded = false;
  AppOpenAd? _appOpen;
  DateTime? _appOpenLoadedAt;
  bool _isLoadingAppOpen = false;

  @override
  AdsState build() {
    ref.onDispose(() {
      _adFreeExpiryTimer?.cancel();
      _lifecycleListener?.dispose();
      _interstitial?.dispose();
      _rewarded?.dispose();
      _appOpen?.dispose();
    });

    final storedMillis = ref.read(sharedPreferencesProvider).getInt(
      _adFreeUntilKey,
    );
    final adFreeUntil = storedMillis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(storedMillis);
    _scheduleAdFreeExpiry(adFreeUntil);
    return AdsState(adFreeUntil: adFreeUntil);
  }

  /// Runs once per launch, as Google recommends. Completes after any consent
  /// or tracking prompt is dismissed, and never throws so startup can't hang.
  Future<void> initialize() async {
    if (_initializeStarted) return;
    _initializeStarted = true;

    try {
      await _gatherConsent();
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _requestTrackingAuthorization();
      }
      await _refreshConsentState(initializeSdk: true);
      _lifecycleListener = AppLifecycleListener(
        onHide: _onAppHidden,
        onShow: _onAppShown,
      );
    } catch (error) {
      _logger.e('Ads initialization failed: $error');
    }
  }

  /// Re-opens the UMP privacy options form from Settings.
  Future<void> showPrivacyOptions() async {
    final completer = Completer<void>();
    await ConsentForm.showPrivacyOptionsForm((formError) {
      if (formError != null) _logger.w(formError.message);
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    await _refreshConsentState(initializeSdk: !state.canRequestAds);
  }

  /// Counts a completed user action (e.g. sharing a card) and shows the
  /// interstitial at a natural break once the frequency cap allows it.
  void registerActionForInterstitial() {
    if (!state.showAds) return;
    _actionCount++;

    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    if (_actionCount % _interstitialEvery != 0 || _isCoolingDown) return;

    _interstitial = null;
    _presentFullScreen<InterstitialAd>(
      onShow: ad.show,
      setCallback: (callback) => ad.fullScreenContentCallback = callback,
      reload: _loadInterstitial,
      label: 'Interstitial',
    );
  }

  /// Plays the rewarded ad; watching it to the end pauses every other ad
  /// format for [_adFreeDuration].
  Future<RewardedAdResult> showRewardedAdFree() async {
    final ad = _rewarded;
    if (!state.canRequestAds || ad == null) {
      _loadRewarded();
      return RewardedAdResult.unavailable;
    }

    final completer = Completer<RewardedAdResult>();
    var earned = false;
    _rewarded = null;
    _presentFullScreen<RewardedAd>(
      onShow: () => ad.show(
        onUserEarnedReward: (_, _) {
          earned = true;
          _grantAdFree();
        },
      ),
      setCallback: (callback) => ad.fullScreenContentCallback = callback,
      reload: _loadRewarded,
      label: 'Rewarded',
      onClosed: (shown) {
        if (completer.isCompleted) return;
        completer.complete(
          !shown
              ? RewardedAdResult.unavailable
              : earned
              ? RewardedAdResult.earned
              : RewardedAdResult.dismissed,
        );
      },
    );
    return completer.future;
  }

  //=============== Consent ==============\\

  /// Requests the latest consent info and shows the UMP form only when the
  /// user's region requires it. A failed update (e.g. offline) still lets
  /// previously granted consent apply.
  Future<void> _gatherConsent() {
    final completer = Completer<void>();
    void done() {
      if (!completer.isCompleted) completer.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((formError) {
        if (formError != null) _logger.w(formError.message);
        done();
      }),
      (formError) {
        _logger.w('Consent info update failed: ${formError.message}');
        done();
      },
    );
    return completer.future;
  }

  /// Shows the iOS tracking prompt once; later launches reuse the answer.
  Future<void> _requestTrackingAuthorization() async {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  }

  Future<void> _refreshConsentState({required bool initializeSdk}) async {
    final canRequestAds = await ConsentInformation.instance.canRequestAds();
    final privacyStatus = await ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();

    // SDK must be initialized before banners react to canRequestAds.
    if (canRequestAds && initializeSdk) {
      await MobileAds.instance.initialize();
    }

    state = AdsState(
      canRequestAds: canRequestAds,
      privacyOptionsRequired:
          privacyStatus == PrivacyOptionsRequirementStatus.required,
      adFreeUntil: state.adFreeUntil,
    );
    if (!canRequestAds) return;
    _loadRewarded();
    if (state.showAds) {
      _loadInterstitial();
      _loadAppOpen();
    }
  }

  //=============== Ad-free break ==============\\

  void _grantAdFree() {
    final until = DateTime.now().add(_adFreeDuration);
    ref
        .read(sharedPreferencesProvider)
        .setInt(_adFreeUntilKey, until.millisecondsSinceEpoch);
    state = AdsState(
      canRequestAds: state.canRequestAds,
      privacyOptionsRequired: state.privacyOptionsRequired,
      adFreeUntil: until,
    );
    _scheduleAdFreeExpiry(until);
  }

  /// Flips [AdsState.showAds] back on when the break ends while the app is
  /// open; a break that ended while closed is simply read as expired.
  void _scheduleAdFreeExpiry(DateTime? until) {
    _adFreeExpiryTimer?.cancel();
    if (until == null) return;
    final remaining = until.difference(DateTime.now());
    if (remaining.isNegative) return;

    _adFreeExpiryTimer = Timer(remaining, () {
      ref.read(sharedPreferencesProvider).remove(_adFreeUntilKey);
      state = AdsState(
        canRequestAds: state.canRequestAds,
        privacyOptionsRequired: state.privacyOptionsRequired,
      );
      if (state.showAds) {
        _loadInterstitial();
        _loadAppOpen();
      }
    });
  }

  //=============== App open ==============\\

  void _onAppHidden() {
    // Full-screen ads background the Flutter view on Android; ignore those.
    if (!_isShowingFullScreenAd) _hiddenAt = DateTime.now();
  }

  void _onAppShown() {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null ||
        DateTime.now().difference(hiddenAt) < _appOpenMinBackground) {
      return;
    }
    _showAppOpen();
  }

  void _showAppOpen() {
    if (!state.showAds || _isShowingFullScreenAd || _isCoolingDown) return;

    final ad = _appOpen;
    final loadedAt = _appOpenLoadedAt;
    if (ad == null ||
        loadedAt == null ||
        DateTime.now().difference(loadedAt) > _appOpenMaxAge) {
      ad?.dispose();
      _appOpen = null;
      _loadAppOpen();
      return;
    }

    _appOpen = null;
    _presentFullScreen<AppOpenAd>(
      onShow: ad.show,
      setCallback: (callback) => ad.fullScreenContentCallback = callback,
      reload: _loadAppOpen,
      label: 'App open',
    );
  }

  //=============== Full-screen plumbing ==============\\

  bool get _isCoolingDown {
    final lastShown = _lastFullScreenShownAt;
    return lastShown != null &&
        DateTime.now().difference(lastShown) < _fullScreenCooldown;
  }

  /// Shows a loaded full-screen ad, tracks it for the shared cooldown and
  /// app open suppression, then disposes it and preloads the next one.
  /// [onClosed] reports whether the ad actually appeared.
  void _presentFullScreen<T extends AdWithoutView>({
    required VoidCallback onShow,
    required void Function(FullScreenContentCallback<T> callback) setCallback,
    required VoidCallback reload,
    required String label,
    void Function(bool shown)? onClosed,
  }) {
    void finish(T ad, {required bool shown}) {
      _isShowingFullScreenAd = false;
      ad.dispose();
      reload();
      onClosed?.call(shown);
    }

    setCallback(
      FullScreenContentCallback<T>(
        onAdDismissedFullScreenContent: (ad) => finish(ad, shown: true),
        onAdFailedToShowFullScreenContent: (ad, error) {
          _logger.w('$label ad failed to show: ${error.message}');
          finish(ad, shown: false);
        },
      ),
    );
    _isShowingFullScreenAd = true;
    _lastFullScreenShownAt = DateTime.now();
    onShow();
  }

  //=============== Loading ==============\\
  // Failed loads are retried lazily on the next request, never in a loop.

  void _loadInterstitial() {
    if (_interstitial != null || _isLoadingInterstitial) return;
    _isLoadingInterstitial = true;

    InterstitialAd.load(
      adUnitId: AppAdUnits.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _isLoadingInterstitial = false;
          _logger.w('Interstitial failed to load: ${error.message}');
        },
      ),
    );
  }

  void _loadRewarded() {
    if (_rewarded != null || _isLoadingRewarded) return;
    _isLoadingRewarded = true;

    RewardedAd.load(
      adUnitId: AppAdUnits.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingRewarded = false;
          _rewarded = ad;
        },
        onAdFailedToLoad: (error) {
          _isLoadingRewarded = false;
          _logger.w('Rewarded failed to load: ${error.message}');
        },
      ),
    );
  }

  void _loadAppOpen() {
    if (_appOpen != null || _isLoadingAppOpen) return;
    _isLoadingAppOpen = true;

    AppOpenAd.load(
      adUnitId: AppAdUnits.appOpen,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingAppOpen = false;
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (error) {
          _isLoadingAppOpen = false;
          _logger.w('App open failed to load: ${error.message}');
        },
      ),
    );
  }
}
