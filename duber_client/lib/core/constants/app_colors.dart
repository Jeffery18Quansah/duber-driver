import 'package:flutter/material.dart';

/// Centralized Duber brand and semantic color tokens aligned with Google Maps UI theme.
class AppColors {
  AppColors._();

  // --- Google Maps / Material 3 Palette ---
  /// Google Blue (#1A73E8): Signature Google Maps navigation blue, brand accent, links
  static const Color duberBlue = Color(0xFF1A73E8);
  static const Color googleBlue = Color(0xFF1A73E8);

  /// Google Green (#1E8E3E): Online availability, active journey progress, positive actions
  static const Color limeGreen = Color(0xFF1E8E3E);
  static const Color googleGreen = Color(0xFF1E8E3E);

  /// Google Amber / Yellow (#F9AB00): Accessibility alerts, important notices
  static const Color marigoldYellow = Color(0xFFF9AB00);
  static const Color googleYellow = Color(0xFFF9AB00);

  /// Google Red (#D93025): Errors, cancellations, decline, destination pin
  static const Color coralRed = Color(0xFFD93025);
  static const Color googleRed = Color(0xFFD93025);

  /// Google Forest Mint (#137333): Verified completion, success states
  static const Color mintGreen = Color(0xFF137333);
  static const Color googleDarkGreen = Color(0xFF137333);

  /// Google Teal (#007A87): Navigation FAB accent from Google Maps
  static const Color googleTeal = Color(0xFF007A87);

  /// Google Periwinkle (#8AB4F8): Supporting highlights
  static const Color lavender = Color(0xFF8AB4F8);

  /// Google Grey 900 (#202124): High-legibility primary text, icons
  static const Color ink = Color(0xFF202124);
  static const Color googleGrey900 = Color(0xFF202124);

  /// Google Grey 700 (#5F6368): Secondary text, labels, subtle icon fills
  static const Color warmGrey700 = Color(0xFF5F6368);
  static const Color googleGrey700 = Color(0xFF5F6368);

  /// Google Grey 300 (#DADCE0): Standard Google 1px outlines, dividers, chip borders
  static const Color warmGrey300 = Color(0xFFDADCE0);
  static const Color googleGrey300 = Color(0xFFDADCE0);

  /// Google Grey 100 (#F1F3F4): Neutral tonal surface, search/pill background
  static const Color googleGrey100 = Color(0xFFF1F3F4);

  /// Google Off-White Canvas (#F8F9FA)
  static const Color ivory = Color(0xFFF8F9FA);

  /// Pure White (#FFFFFF): Surface cards, bottom sheets, FAB backgrounds
  static const Color white = Color(0xFFFFFFFF);

  // --- Semantic Aliases ---
  static const Color primary = googleBlue;
  static const Color secondary = googleGreen;
  static const Color accent = googleBlue;
  static const Color background = ivory;
  static const Color surface = white;
  static const Color textPrimary = ink;
  static const Color textSecondary = warmGrey700;
  static const Color textDisabled = warmGrey300;
  static const Color divider = warmGrey300;
  static const Color error = coralRed;
  static const Color success = mintGreen;
  static const Color warning = marigoldYellow;
  static const Color verification = lavender;

  // Legacy aliases
  static const Color lime = limeGreen;
  static const Color yellow = marigoldYellow;
  static const Color coral = coralRed;
  static const Color mint = mintGreen;
  static const Color greyText = warmGrey700;
  static const Color surfaceGrey = warmGrey300;
  static const Color sky = duberBlue;
  static const Color black = ink;

  // Google Maps tonal container tints (soft, uncluttered background fills)
  static const Color limeTint = Color(0xFFE6F4EA);     // Google green tint
  static const Color greenTint = Color(0xFFE6F4EA);
  static const Color yellowTint = Color(0xFFFEF7E0);   // Google amber tint
  static const Color coralTint = Color(0xFFFCE8E6);    // Google red tint
  static const Color mintTint = Color(0xFFE6F4EA);
  static const Color lavenderTint = Color(0xFFF1F3F4);
  static const Color blueTint = Color(0xFFE8F0FE);     // Google blue tint
}
