import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Archivo gives display headings a compact, strong voice. Lato keeps
/// smaller UI text legible.
///
/// Both are bundled (OFL) so text renders the same offline. If a font ever
/// fails to load, the platform default is used; sizes and weights still hold.
class AppTypography {
  AppTypography._();

  static const String display = 'Archivo';
  static const String sans = 'Lato';

  static TextStyle _display(
    double size, {
    double height = 1.1,
    double spacing = -0.5,
  }) {
    return TextStyle(
      fontFamily: display,
      fontSize: size,
      height: height,
      letterSpacing: spacing,
      fontWeight: FontWeight.w700,
      color: AppColors.charcoal,
    );
  }

  static TextStyle _sans(
    double size,
    FontWeight weight, {
    double height = 1.4,
    double spacing = 0,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: sans,
      fontSize: size,
      height: height,
      letterSpacing: spacing,
      fontWeight: weight,
      color: color ?? AppColors.charcoal,
    );
  }

  static final TextTheme textTheme = TextTheme(
    displayLarge: _display(44, height: 1.05),
    displayMedium: _display(36),
    displaySmall: _display(34, height: 1.08),
    headlineLarge: _display(28),
    headlineMedium: _display(24),
    headlineSmall: _display(21),
    titleLarge: _sans(18, FontWeight.w600, height: 1.3),
    titleMedium: _sans(16, FontWeight.w600, height: 1.35),
    titleSmall: _sans(14, FontWeight.w600, height: 1.35),
    bodyLarge: _sans(16, FontWeight.w400, height: 1.5),
    bodyMedium: _sans(16, FontWeight.w400, height: 1.5),
    bodySmall: _sans(
      13,
      FontWeight.w400,
      height: 1.4,
      color: AppColors.textSecondary,
    ),
    labelLarge: _sans(15, FontWeight.w600, spacing: 0.1),
    labelMedium: _sans(13, FontWeight.w600, spacing: 0.1),
    labelSmall: _sans(
      11,
      FontWeight.w600,
      spacing: 1.0,
      color: AppColors.textSecondary,
    ),
  );

  /// Compact caption; reserved tracking is kept for the brand on product cards.
  static final TextStyle eyebrow = _sans(
    11,
    FontWeight.w600,
    spacing: 0.4,
    color: AppColors.textSecondary,
  );
  static final TextStyle brand = _sans(
    12,
    FontWeight.w600,
    spacing: 0.4,
    color: AppColors.textSecondary,
  );

  /// Prices: same sans family, slightly heavier, tabular figures so columns line up.
  static final TextStyle price = _sans(
    16,
    FontWeight.w600,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
