import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color kcPrimary = Color(0xFF5B5CF0);
  static const Color kcSecondary = Color(0xFF8B7FFF);
  static const Color kcAccent = Color(0xFFFFB547);

  static const Color kcBackgroundLight = Color(0xFFF8FAFC);
  static const Color kcBackgroundDark = Color(0xFF0F172A);

  static const Color kcSurfaceLight = Color(0xFFFFFFFF);
  static const Color kcSurfaceDark = Color(0xFF1E293B);

  static const Color kcTextPrimaryLight = Color(0xFF111827);
  static const Color kcTextSecondaryLight = Color(0xFF6B7280);

  static const Color kcTextPrimaryDark = Color(0xFFF8FAFC);
  static const Color kcTextSecondaryDark = Color(0xFFCBD5E1);

  static const Color kcBorderLight = Color(0xFFE5E7EB);
  static const Color kcBorderDark = Color(0xFF334155);

  static const Color kcSuccess = Color(0xFF22C55E);
  static const Color kcWarning = Color(0xFFF59E0B);
  static const Color kcError = Color(0xFFEF4444);

  static const Color kcFavorite = Color(0xFFFF5C7C);

  static const Color kcQuoteCard = Color(0xFFF4F2FF);

  /// Soft accent gradient anchored at the bottom-left corner, giving quote
  /// cards a premium tinted glow in both themes.
  static LinearGradient cardAccentGradient({
    required bool isDarkMode,
    required Color base,
  }) {
    final accent = isDarkMode ? kcSecondary : kcPrimary;
    return LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      stops: const [0, 0.55],
      colors: [
        Color.alphaBlend(
          accent.withValues(alpha: isDarkMode ? 0.24 : 0.14),
          base,
        ),
        base,
      ],
    );
  }
}
