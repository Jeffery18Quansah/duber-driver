import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:flutter/material.dart';

/// Unmissable accessibility alert banner for visually impaired riders.
///
/// Follows AGENTS.md and Duber Design System v1.0.
/// Background: Marigold Yellow (#FFC82C), Foreground: Ink (#0F172A).
class DuberAccessibilityBanner extends StatelessWidget {
  const DuberAccessibilityBanner({
    super.key,
    this.title = 'Passenger is visually impaired',
    this.subtitle = 'Be extra attentive. Follow the audio handshake.',
    this.onTap,
    this.showTrailingArrow = true,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showTrailingArrow;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Accessibility notice: $title. ${subtitle ?? ""}',
      child: Material(
        color: AppColors.marigoldYellow,
        borderRadius: DuberRadii.borderMd,
        child: InkWell(
          onTap: onTap,
          borderRadius: DuberRadii.borderMd,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: compact ? 10 : 12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: compact ? 32 : 36,
                  height: compact ? 32 : 36,
                  decoration: const BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.accessibility_new_rounded,
                    color: AppColors.marigoldYellow,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 14 : 15,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.ink.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                            fontSize: compact ? 11 : 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (showTrailingArrow) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.ink,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
