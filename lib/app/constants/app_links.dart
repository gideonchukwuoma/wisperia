import 'package:flutter/foundation.dart';

/// External links surfaced in Settings → About.
///
/// TODO: replace the placeholder values before release. App Store review,
/// Google Play and AdMob all require a reachable privacy policy URL.
abstract final class AppLinks {
  static const privacyPolicy = 'https://wisperia.app/privacy'; // TODO
  static const termsOfService = 'https://wisperia.app/terms'; // TODO
  static const supportEmail = 'support@wisperia.app'; // TODO

  static const _playStoreListing =
      'https://play.google.com/store/apps/details?id=com.wisperia';

  /// TODO: swap `id0000000000` for the App Store id once the app is listed.
  static const _appStoreListing =
      'https://apps.apple.com/app/id0000000000?action=write-review';

  static String get storeListing => defaultTargetPlatform == TargetPlatform.iOS
      ? _appStoreListing
      : _playStoreListing;
}
