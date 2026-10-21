import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:flutter/material.dart';

/// Centralized Duber application theme.
///
/// Built on ThemeData, ColorScheme, and Outfit typography.
/// Follows AGENTS.md and the Duber Design System v1.0 specification.
class AppTheme {
  AppTheme._();

  static ThemeData get theme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.duberBlue,
      onPrimary: AppColors.white,
      secondary: AppColors.limeGreen,
      onSecondary: AppColors.ink,
      error: AppColors.coralRed,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      outline: AppColors.warmGrey300,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTextStyles.fontFamily,
      fontFamilyFallback: const ['Outfit', 'sans-serif'],
      scaffoldBackgroundColor: AppColors.ivory,
      colorScheme: colorScheme,
      dividerColor: AppColors.warmGrey300,
      visualDensity: VisualDensity.standard,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
    );

    return base.copyWith(
      textTheme: TextTheme(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        displaySmall: AppTextStyles.h3,
        headlineMedium: AppTextStyles.title,
        titleLarge: AppTextStyles.heading,
        titleMedium:
            AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
        titleSmall: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
        labelMedium: AppTextStyles.label,
        labelSmall: AppTextStyles.micro,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.ink,
        titleTextStyle: AppTextStyles.heading,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: DuberRadii.borderCard,
          side: BorderSide(color: AppColors.warmGrey300, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.duberBlue,
          foregroundColor: AppColors.white,
          elevation: 1,
          shadowColor: const Color(0x33000000),
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.warmGrey300, width: 1),
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.duberBlue,
          textStyle: AppTextStyles.button.copyWith(fontSize: 15),
          shape: const StadiumBorder(),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.limeGreen,
        secondarySelectedColor: AppColors.limeGreen,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.warmGrey300, width: 1),
        ),
        labelStyle: AppTextStyles.label.copyWith(color: AppColors.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.warmGrey700),
        labelStyle: AppTextStyles.body.copyWith(color: AppColors.warmGrey700),
        border: const OutlineInputBorder(
          borderRadius: DuberRadii.borderMd,
          borderSide: BorderSide(color: AppColors.warmGrey300, width: 1),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: DuberRadii.borderMd,
          borderSide: BorderSide(color: AppColors.warmGrey300, width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: DuberRadii.borderMd,
          borderSide: BorderSide(color: AppColors.duberBlue, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: DuberRadii.borderMd,
          borderSide: BorderSide(color: AppColors.coralRed, width: 1.5),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: DuberRadii.borderMd,
          borderSide: BorderSide(color: AppColors.coralRed, width: 2),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: DuberRadii.sheetTop,
        ),
      ),
    );
  }
}
