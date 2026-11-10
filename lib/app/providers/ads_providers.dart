import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:logger/logger.dart';

import '../constants/app_ad_units.dart';

/// Ad readiness resolved from the consent flow.
class AdsState {
  const AdsState({
    this.canRequestAds = false,
    this.privacyOptionsRequired = false,
  });

  /// Whether consent (UMP) allows ad requests and the SDK is initialized.
  final bool canRequestAds;

  /// Whether the user must be offered a way to revisit their consent choice
  /// (GDPR regions), surfaced as a Settings row.
  final bool privacyOptionsRequired;
}

final adsControllerProvider = NotifierProvider<AdsController, AdsState>(
  AdsController.new,
);

/// Owns the AdMob lifecycle: gathers consent (Google UMP, then App Tracking
/// Transparency on iOS), initializes the SDK, and serves a frequency-capped
/// interstitial. Banners read [AdsState.canRequestAds] to know when to load.
class AdsController extends Notifier<AdsState> {
  /// Show an interstitial on every Nth registered action…
  static const _interstitialEvery = 2;

  /// …but never more often than this.
  static const _interstitialCooldown = Duration(minutes: 2);

  final _logger = Logger(printer: PrettyPrinter(methodCount: 0));

  bool _initializeStarted = false;
  InterstitialAd? _interstitial;
  bool _isLoadingInterstitial = false;
  int _actionCount = 0;
  DateTime? _lastInterstitialShownAt;

  @override
  AdsState build() {
    ref.onDispose(() => _interstitial?.dispose());
    return const AdsState();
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
    if (!state.canRequestAds) return;
    _actionCount++;

    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }

    final lastShown = _lastInterstitialShownAt;
    final coolingDown =
        lastShown != null &&
        DateTime.now().difference(lastShown) < _interstitialCooldown;
    if (_actionCount % _interstitialEvery != 0 || coolingDown) return;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _logger.w('Interstitial failed to show: ${error.message}');
        ad.dispose();
        _loadInterstitial();
      },
    );
    _interstitial = null;
    _lastInterstitialShownAt = DateTime.now();
    ad.show();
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
    );
    if (canRequestAds) _loadInterstitial();
  }

  //=============== Interstitial ==============\\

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
          // Retried lazily on the next registered action, not in a loop.
          _isLoadingInterstitial = false;
          _logger.w('Interstitial failed to load: ${error.message}');
        },
      ),
    );
  }
}
