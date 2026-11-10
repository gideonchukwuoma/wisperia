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

  //=============== Release units (TODO: replace) ==============\\
  static const _releaseBannerAndroid = 'ca-app-pub-3272173606771259/5072784651';
  static const _releaseBannerIOS = _testBannerIOS;
  static const _releaseInterstitialAndroid =
      'ca-app-pub-3272173606771259/4834034946';
  static const _releaseInterstitialIOS = _testInterstitialIOS;

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  static String get banner => kReleaseMode
      ? (_isIOS ? _releaseBannerIOS : _releaseBannerAndroid)
      : (_isIOS ? _testBannerIOS : _testBannerAndroid);

  static String get interstitial => kReleaseMode
      ? (_isIOS ? _releaseInterstitialIOS : _releaseInterstitialAndroid)
      : (_isIOS ? _testInterstitialIOS : _testInterstitialAndroid);
}
