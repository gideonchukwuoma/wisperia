/// Asset paths for the PNG images bundled under `assets/png/`.
abstract final class AppPngs {
  static const String appIcon = 'assets/png/app_icon.png';
  static const String appIconAlt = 'assets/png/app_icon_alt.png';
  static const String appWordLogo = 'assets/png/app_word_logo.png';
  static const String appIconWithOrange = 'assets/png/app_icon_with_orange.png';

  /// Brand marks a card may pick from for its corner watermark.
  static const List<String> all = [
    appIcon,
    appIconAlt,
    appWordLogo,
    appIconWithOrange,
  ];
}
