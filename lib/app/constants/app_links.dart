import 'package:flutter/foundation.dart';

/// External links surfaced in Settings → About.

/// Google Play and AdMob all require a reachable privacy policy URL.
abstract final class AppLinks {
  static const privacyPolicy =
      'https://www.freeprivacypolicy.com/live/396f2f4b-67f3-4e09-8eaf-56649ff5275e';
  static const termsOfService = 'https://wisperia.app/terms';
  static const supportEmail = 'miraclechimdinduu@gmail.com';

  static const _playStoreListing =
      'https://play.google.com/store/apps/details?id=com.wisperia';

  /// TODO: swap `id0000000000` for the App Store id once the app is listed.
  static const _appStoreListing =
      'https://apps.apple.com/app/id0000000000?action=write-review';

  static String get storeListing => defaultTargetPlatform == TargetPlatform.iOS
      ? _appStoreListing
      : _playStoreListing;
}
