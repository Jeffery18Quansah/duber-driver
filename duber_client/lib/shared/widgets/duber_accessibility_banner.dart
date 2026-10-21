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
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.yellowTint,
          borderRadius: DuberRadii.borderCard,
          border: Border.all(
            color: AppColors.marigoldYellow.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: DuberRadii.borderCard,
          child: InkWell(
            onTap: onTap,
            borderRadius: DuberRadii.borderCard,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: compact ? 10 : 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: compact ? 32 : 36,
                    height: compact ? 32 : 36,
                    decoration: BoxDecoration(
                      color: AppColors.marigoldYellow.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.accessibility_new_rounded,
                      color: Color(0xFFB06000),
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
                            color: const Color(0xFFB06000),
                            fontWeight: FontWeight.w700,
                            fontSize: compact ? 13 : 14,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.warmGrey700,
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
                      color: Color(0xFFB06000),
                      size: 20,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
