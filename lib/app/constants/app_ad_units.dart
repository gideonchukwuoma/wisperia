import 'package:flutter/foundation.dart';

/// AdMob ad unit ids per platform. Debug builds always use Google's official
/// test units so development traffic never hits the live account.
///
/// Replace the `_release*` values with the real units from the AdMob console
/// (format `ca-app-pub-xxxxxxxxxxxxxxxx/yyyyyyyyyy`) before shipping. The app
/// ids live natively in AndroidManifest.xml and Info.plist.
abstract final class AppAdUnits {
  //=============== Google test units ==============\\
  static const _testBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
  static const _testBannerIOS = 'ca-app-pub-3940256099942544/2435281174';
  static const _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const _testInterstitialIOS = 'ca-app-pub-3940256099942544/4411468910';
  static const _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const _testRewardedIOS = 'ca-app-pub-3940256099942544/1712485313';
  static const _testAppOpenAndroid = 'ca-app-pub-3940256099942544/9257395921';
  static const _testAppOpenIOS = 'ca-app-pub-3940256099942544/5575463023';
  static const _testNativeAndroid = 'ca-app-pub-3940256099942544/2247696110';
  static const _testNativeIOS = 'ca-app-pub-3940256099942544/3986624511';

  //=============== Release units (TODO: replace) ==============\\
  static const _releaseBannerAndroid = 'ca-app-pub-3272173606771259/5072784651';
  static const _releaseBannerIOS = _testBannerIOS;
  static const _releaseInterstitialAndroid =
      'ca-app-pub-3272173606771259/4834034946';
  static const _releaseInterstitialIOS = _testInterstitialIOS;
  static const _releaseRewardedAndroid =
      'ca-app-pub-3272173606771259/2917394601';
  static const _releaseRewardedIOS = _testRewardedIOS;
  static const _releaseAppOpenAndroid =
      'ca-app-pub-3272173606771259/3329381582';
  static const _releaseAppOpenIOS = _testAppOpenIOS;
  static const _releaseNativeAndroid = 'ca-app-pub-3272173606771259/8991762641';
  static const _releaseNativeIOS = _testNativeIOS;

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static String get banner => kReleaseMode
      ? (_isIOS ? _releaseBannerIOS : _releaseBannerAndroid)
      : (_isIOS ? _testBannerIOS : _testBannerAndroid);

  static String get interstitial => kReleaseMode
      ? (_isIOS ? _releaseInterstitialIOS : _releaseInterstitialAndroid)
      : (_isIOS ? _testInterstitialIOS : _testInterstitialAndroid);

  static String get rewarded => kReleaseMode
      ? (_isIOS ? _releaseRewardedIOS : _releaseRewardedAndroid)
      : (_isIOS ? _testRewardedIOS : _testRewardedAndroid);

  static String get appOpen => kReleaseMode
      ? (_isIOS ? _releaseAppOpenIOS : _releaseAppOpenAndroid)
      : (_isIOS ? _testAppOpenIOS : _testAppOpenAndroid);

  static String get native => kReleaseMode
      ? (_isIOS ? _releaseNativeIOS : _releaseNativeAndroid)
      : (_isIOS ? _testNativeIOS : _testNativeAndroid);
}
