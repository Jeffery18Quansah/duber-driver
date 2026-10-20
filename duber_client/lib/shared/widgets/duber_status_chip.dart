import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:flutter/material.dart';

enum DuberChipType {
  online,
  offline,
  accessibility,
  verified,
}

/// Standard status chip from Duber Design System v1.0.
class DuberStatusChip extends StatelessWidget {
  const DuberStatusChip({
    super.key,
    required this.type,
    this.label,
  });

  final DuberChipType type;
  final String? label;

  const DuberStatusChip.online({super.key, this.label})
      : type = DuberChipType.online;
  const DuberStatusChip.offline({super.key, this.label})
      : type = DuberChipType.offline;
  const DuberStatusChip.accessibility({super.key, this.label})
      : type = DuberChipType.accessibility;
  const DuberStatusChip.verified({super.key, this.label})
      : type = DuberChipType.verified;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    Color borderColor;
    Widget leading;
    String text;

    switch (type) {
      case DuberChipType.online:
        bgColor = AppColors.limeTint;
        textColor = AppColors.ink;
        borderColor = AppColors.limeGreen.withValues(alpha: 0.5);
        text = label ?? 'Online';
        leading = Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.limeGreen,
            shape: BoxShape.circle,
          ),
        );
        break;
      case DuberChipType.offline:
        bgColor = AppColors.white;
        textColor = AppColors.warmGrey700;
        borderColor = AppColors.warmGrey300;
        text = label ?? 'Offline';
        leading = Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.warmGrey700,
            shape: BoxShape.circle,
          ),
        );
        break;
      case DuberChipType.accessibility:
        bgColor = AppColors.marigoldYellow;
        textColor = AppColors.ink;
        borderColor = Colors.transparent;
        text = label ?? 'Accessibility';
        leading = const Icon(
          Icons.accessibility_new_rounded,
          size: 14,
          color: AppColors.ink,
        );
        break;
      case DuberChipType.verified:
        bgColor = AppColors.lavender;
        textColor = AppColors.ink;
        borderColor = Colors.transparent;
        text = label ?? 'Verified';
        leading = const Icon(
          Icons.verified_rounded,
          size: 14,
          color: AppColors.ink,
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: DuberRadii.borderPill,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          leading,
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
