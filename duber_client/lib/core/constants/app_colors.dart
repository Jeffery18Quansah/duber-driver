import 'package:flutter/material.dart';

/// Centralized Duber brand and semantic color tokens.
///
/// Reference: AGENTS.md and Duber Driver App Design System v1.0.
/// All hex values must strictly adhere to the authoritative specification.
class AppColors {
  AppColors._();

  // --- Official Duber Brand Palette ---
  /// Duber Blue (#007BFF): Brand identity, links, selected states, accents
  static const Color duberBlue = Color(0xFF007BFF);

  /// Lime Green (#A3E635): Primary actions, online availability, Go/Online, positive actions
  static const Color limeGreen = Color(0xFFA3E635);

  /// Marigold Yellow (#FFC82C): Accessibility alerts, urgent attention, important notices
  static const Color marigoldYellow = Color(0xFFFFC82C);

  /// Coral Red (#FF6B6B): Errors, stop, danger, cancellations, critical states
  static const Color coralRed = Color(0xFFFF6B6B);

  /// Mint Green (#10B981): Success, verified, completed, positive completion states
  static const Color mintGreen = Color(0xFF10B981);

  /// Lavender / Periwinkle (#A78BFA): Verification, secret-code card, supporting highlights
  static const Color lavender = Color(0xFFA78BFA);

  /// Ink / Near Black (#0F172A): Primary text, dark surfaces, icons, headings
  static const Color ink = Color(0xFF0F172A);

  /// Warm Grey 700 (#6B7280): Secondary text, labels, supporting descriptions
  static const Color warmGrey700 = Color(0xFF6B7280);

  /// Warm Grey 300 (#D1D5DB): Dividers, borders, disabled elements, subtle backgrounds
  static const Color warmGrey300 = Color(0xFFD1D5DB);

  /// Ivory / Off White (#FAF9F6): Warm app background and neutral surfaces
  static const Color ivory = Color(0xFFFAF9F6);

  /// Pure White (#FFFFFF): Elevated cards, sheets, text on dark/brand fills
  static const Color white = Color(0xFFFFFFFF);

  // --- Semantic Aliases & Backward Compatibility ---
  static const Color primary = duberBlue;
  static const Color secondary = limeGreen;
  static const Color accent = duberBlue;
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

  // Convenient legacy aliases
  static const Color lime = limeGreen;
  static const Color yellow = marigoldYellow;
  static const Color coral = coralRed;
  static const Color mint = mintGreen;
  static const Color greyText = warmGrey700;
  static const Color surfaceGrey = warmGrey300;
  static const Color sky = duberBlue;
  static const Color black = ink;

  // Quiet surfaces keep the interface ordered; semantic colors remain reserved
  // for actions, alerts, verification, and completion states.
  static const Color limeTint = Color(0xFFF3F4F6);
  static const Color yellowTint = Color(0xFFFFFBEB);
  static const Color coralTint = Color(0xFFFEF7F7);
  static const Color mintTint = Color(0xFFF2FBF7);
  static const Color lavenderTint = Color(0xFFF5F6F8);
  static const Color blueTint = Color(0xFFF4F6F8);
}
