import 'package:flutter/material.dart';

/// STYVA palette: pure white pages, near-black text, neutral greys. Colour in
/// the UI comes from the product photography, not from the chrome. Screens
/// should use these tokens (or the derived `Theme.of(context).colorScheme`)
/// rather than literal colours.
///
/// Contrast (WCAG 2.1), checked for every text pairing:
/// - charcoal on background 18.9:1; background on charcoal (button text) 18.9:1
/// - textSecondary on background 5.3:1, on surfaceMuted 4.9:1
/// - stoneDark on background 7.0:1 -- use it, not [stone], for accent *text*
/// - charcoal on stone 12.7:1, so [stone] is for surfaces/lines with charcoal on top
/// - outline on background 3.6:1 (meets 3:1 for field boundaries)
/// - disabledText on surfaceMuted 4.7:1, on background 5.1:1
/// - error on background 7.4:1, success on background 6.3:1
class AppColors {
  AppColors._();

  /// Page background. Pure white. Also the light text/icon colour on charcoal
  /// (primary button labels, snack bars, the splash wordmark).
  static const Color background = Color(0xFFFFFFFF);

  /// Primary text, primary buttons, icons, strong emphasis.
  static const Color charcoal = Color(0xFF111111);

  /// Neutral mid-grey for surfaces, badges and thin rules. Not for text.
  static const Color stone = Color(0xFFD4D4D4);

  /// Darker neutral, safe for small accent text on white.
  static const Color stoneDark = Color(0xFF595959);

  /// Cards, sheets, text fields. Same as [background]: separation comes from
  /// borders and whitespace, not from a tinted page.
  static const Color white = Color(0xFFFFFFFF);

  /// Muted secondary text (captions, metadata, helper text).
  static const Color textSecondary = Color(0xFF6B6B6B);

  /// Text-field and outlined-control borders.
  static const Color outline = Color(0xFF878787);

  /// Subtle dividers and card borders (decorative, not a control boundary).
  static const Color border = Color(0xFFE5E5E5);

  /// Image placeholders, unselected chips, disabled button fills.
  static const Color surfaceMuted = Color(0xFFF5F5F5);

  static const Color disabledText = Color(0xFF6E6E6E);

  static const Color error = Color(0xFFA3261E);
  static const Color success = Color(0xFF2F6B4F);
}
