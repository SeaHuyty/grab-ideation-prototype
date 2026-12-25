import 'package:flutter/material.dart';

/// Colors from Figma (MVP v3, Core journey).
abstract final class AppColors {
  static const green = Color(0xFF00B14F);
  static const greenActive = Color(0xFF4FAD59);
  static const greenText = Color(0xFF00803B);
  static const greenDark = Color(0xFF006A2F);
  static const greenLight = Color(0xFFCCEFDC);

  static const ink = Color(0xFF1C1C1C);
  static const muted = Color(0xFF737373);
  static const mutedSmall = Color(0xFF676767);

  static const border = Color(0xFFE6E6E6);
  static const dotInactive = Color(0xFFC4C4C4);
}

abstract final class AppTheme {
  static const fontFamily = 'KantumruyPro';

  /// Side margin of every screen.
  static const pageMargin = 16.0;

  static ThemeData light() {
    return ThemeData(
      fontFamily: fontFamily,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        primary: AppColors.green,
        surface: Colors.white,
      ),
      // Material adds letter spacing and line height that Figma does not have.
      textTheme: const TextTheme(
        bodyMedium: TextStyle(letterSpacing: 0, height: 1.18),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          color: Colors.white,
        ),
      ),
    );
  }
}
