import 'package:duber_client/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Centralized Duber typography system using the Outfit typeface.
///
/// Hierarchy follows AGENTS.md and the Duber Design System v1.0 reference board.
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Outfit';

  // --- Design System Board Type Scale ---

  /// Heading 1: H1 / 32px / Semibold (600)
  /// For screen titles and key messages
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    color: AppColors.ink,
    height: 1.2,
  );

  /// Heading 2: H2 / 24px / Semibold (600)
  /// Section headers and important content
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: AppColors.ink,
    height: 1.25,
  );

  /// Heading 3: H3 / 20px / Semibold (600)
  /// Card titles and emphasis
  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppColors.ink,
    height: 1.3,
  );

  /// Body Large: 16px / Regular (400)
  /// Primary body text, landmark descriptions, instructions
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.45,
  );

  /// Body: 14px / Regular (400)
  /// Secondary text, labels, supporting descriptions
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.warmGrey700,
    height: 1.45,
  );

  /// Caption: 12px / Medium (500)
  /// Chips, metadata, and small labels
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.warmGrey700,
    height: 1.35,
  );

  // --- Specialized Semantic Styles from AGENTS.md ---

  /// Display: 32px / ExtraBold (800)
  /// Fare and the most important trip numbers
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: AppColors.ink,
    height: 1.1,
  );

  /// Secret Code Word: 28px / ExtraBold (800)
  /// High contrast, letter-spacing 1.4
  static const TextStyle codeWord = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    color: AppColors.ink,
    height: 1.2,
  );

  /// Button: 16px / Bold (700)
  /// Standard button label
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.ink,
    height: 1.2,
  );

  /// Screen Title: 28px / Bold (700)
  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: AppColors.ink,
    height: 1.2,
  );

  /// Title: 24px / Bold (700)
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.ink,
    height: 1.25,
  );

  /// Heading: 20px / SemiBold (600)
  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppColors.ink,
    height: 1.3,
  );

  /// Label: 12px / SemiBold (600)
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.warmGrey700,
    height: 1.3,
  );

  /// Micro / Uppercase Tag: 11px / Bold (700)
  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AppColors.warmGrey700,
    height: 1.2,
  );

  /// Brand display
  static const TextStyle brand = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: AppColors.duberBlue,
    height: 1.0,
  );

  /// Section Title
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.ink,
    height: 1.2,
  );
}
