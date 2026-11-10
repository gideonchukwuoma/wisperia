import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900),
      displayMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      displaySmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
      titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900),
      titleMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      titleSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
      bodyLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      bodyMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
      bodySmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
      labelLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      labelMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
      labelSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.kcBackgroundLight,
      colorScheme: const ColorScheme.light(
        primary: AppColors.kcPrimary,
        secondary: AppColors.kcSecondary,
        surface: AppColors.kcSurfaceLight,
        error: AppColors.kcError,
      ),
      textTheme: textTheme,
      cupertinoOverrideTheme: _cupertinoTheme,
    );
  }

  /// Brand tint for the Cupertino/liquid glass widgets used on iOS;
  /// brightness is still derived from the Material theme.
  static const _cupertinoTheme = CupertinoThemeData(
    primaryColor: AppColors.kcPrimary,
  );

  static ThemeData dark() {
    final textTheme =
        GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ).copyWith(
          displayLarge: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
          ),
          displayMedium: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
          ),
          displaySmall: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
          ),
          titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900),
          titleMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          titleSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          bodyLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          bodyMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          bodySmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
          labelLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          labelMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          labelSmall: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.kcBackgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.kcPrimary,
        secondary: AppColors.kcSecondary,
        surface: AppColors.kcSurfaceDark,
        error: AppColors.kcError,
      ),
      textTheme: textTheme,
      cupertinoOverrideTheme: _cupertinoTheme,
    );
  }
}
