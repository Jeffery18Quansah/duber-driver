import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:flutter/material.dart';

enum DuberButtonVariant {
  primary,
  secondary,
  tertiary,
  danger,
  navigational,
}

/// Standardized Duber button adhering to the design system.
///
/// Primary: Lime green fill with ink text (for Go Online, Accept, Complete)
/// Secondary: Ink fill with white text (for Go Offline, Arrival)
/// Tertiary: Transparent fill with border (for View Details, Cancel, Dismiss)
/// Danger: Coral red fill (for Stop, Critical Cancel)
/// Navigational: Duber blue fill with white text
class DuberButton extends StatelessWidget {
  const DuberButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DuberButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.height = 48.0,
    this.width,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final DuberButtonVariant variant;
  final Widget? icon;
  final Widget? trailingIcon;
  final bool isLoading;
  final double height;
  final double? width;
  final String? semanticLabel;

  const DuberButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.height = 48.0,
    this.width,
    this.semanticLabel,
  }) : variant = DuberButtonVariant.primary;

  const DuberButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.height = 48.0,
    this.width,
    this.semanticLabel,
  }) : variant = DuberButtonVariant.secondary;

  const DuberButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.height = 48.0,
    this.width,
    this.semanticLabel,
  }) : variant = DuberButtonVariant.tertiary;

  const DuberButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.height = 48.0,
    this.width,
    this.semanticLabel,
  }) : variant = DuberButtonVariant.danger;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case DuberButtonVariant.primary:
        backgroundColor =
            isEnabled ? AppColors.duberBlue : AppColors.googleGrey100;
        foregroundColor = isEnabled ? AppColors.white : AppColors.warmGrey700;
        break;
      case DuberButtonVariant.secondary:
        backgroundColor =
            isEnabled ? AppColors.googleGrey100 : AppColors.white;
        foregroundColor = isEnabled ? AppColors.ink : AppColors.warmGrey700;
        borderSide = const BorderSide(
          color: AppColors.warmGrey300,
          width: 1.0,
        );
        break;
      case DuberButtonVariant.tertiary:
        backgroundColor = Colors.transparent;
        foregroundColor = isEnabled ? AppColors.ink : AppColors.warmGrey700;
        borderSide = const BorderSide(
          color: AppColors.warmGrey300,
          width: 1.0,
        );
        break;
      case DuberButtonVariant.danger:
        backgroundColor =
            isEnabled ? AppColors.coralTint : AppColors.googleGrey100;
        foregroundColor = isEnabled ? AppColors.coralRed : AppColors.warmGrey700;
        borderSide = BorderSide(
          color: isEnabled
              ? AppColors.coralRed.withValues(alpha: 0.3)
              : Colors.transparent,
          width: 1.0,
        );
        break;
      case DuberButtonVariant.navigational:
        backgroundColor =
            isEnabled ? AppColors.googleTeal : AppColors.googleGrey100;
        foregroundColor = isEnabled ? AppColors.white : AppColors.warmGrey700;
        break;
    }

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: 48,
          minWidth: 48,
          maxHeight: height,
        ),
        child: SizedBox(
          width: width,
          height: height,
          child: Material(
            color: backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: DuberRadii.borderPill,
              side: borderSide,
            ),
            clipBehavior: Clip.antiAlias,
            elevation: variant == DuberButtonVariant.primary ? 1 : 0,
            shadowColor: const Color(0x26000000),
            child: InkWell(
              onTap: isEnabled ? onPressed : null,
              borderRadius: DuberRadii.borderPill,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (isLoading) ...[
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(foregroundColor),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ] else if (icon != null) ...[
                      IconTheme(
                        data: IconThemeData(color: foregroundColor, size: 20),
                        child: icon!,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: AppTextStyles.button.copyWith(
                          color: foregroundColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (!isLoading && trailingIcon != null) ...[
                      const SizedBox(width: 8),
                      IconTheme(
                        data: IconThemeData(color: foregroundColor, size: 20),
                        child: trailingIcon!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
