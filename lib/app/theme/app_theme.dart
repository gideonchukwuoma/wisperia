import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      displayMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
      titleMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
      bodyLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
      bodyMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w400),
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
    );
  }

  static ThemeData dark() {
    final textTheme =
        GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ).copyWith(
          displayLarge: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
          ),
          displayMedium: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
          ),
          titleLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          titleMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          bodyLarge: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
          bodyMedium: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w400),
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
    );
  }
}
