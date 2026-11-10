import 'package:flutter/material.dart';

enum FormFactorType { mobile, tablet, desktop }

extension StyledContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get width => screenSize.width;
  double get height => screenSize.height;
  ThemeData get theme => Theme.of(this);

  FormFactorType get formFactor {
    if (width < 600) {
      return FormFactorType.mobile;
    } else if (width < 900) {
      return FormFactorType.tablet;
    } else {
      return FormFactorType.desktop;
    }
  }

  bool get isMobile => formFactor == FormFactorType.mobile;
  bool get isTablet => formFactor == FormFactorType.tablet;
  bool get isDesktop => formFactor == FormFactorType.desktop;
  bool get isDesktopOrTablet => isTablet || isDesktop;

  ColorScheme get colorScheme => theme.colorScheme;

  /// Whether platform widgets should render their iOS (liquid glass) variant.
  bool get isIOS => theme.platform == TargetPlatform.iOS;

  /// Space reserved by floating bars around the current body. Non-zero only
  /// under the iOS glass scaffold, where content scrolls behind its bars;
  /// on Android the scaffold's SafeArea has already consumed it.
  EdgeInsets get barInsets => MediaQuery.paddingOf(this);
}

extension SizedBoxExtension on int {
  Widget get toHeight {
    return SizedBox(height: toDouble());
  }

  Widget get toWidth {
    return SizedBox(width: toDouble());
  }
}

extension IterableExtension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
