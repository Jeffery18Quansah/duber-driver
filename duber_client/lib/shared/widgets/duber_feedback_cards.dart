import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:flutter/material.dart';

/// Dark Accessibility First Showcase Card from Design System v1.0.
class DuberAccessibilityHeroCard extends StatelessWidget {
  const DuberAccessibilityHeroCard({
    super.key,
    this.title = 'Same destination.\nMore support.',
    this.description =
        'We\'re here to make every ride safer and more comfortable for all passengers.',
    this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: DuberRadii.borderCard,
        boxShadow: DuberShadows.elevation2,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: DuberRadii.borderCard,
        child: InkWell(
          onTap: onTap,
          borderRadius: DuberRadii.borderCard,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Yellow badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.marigoldYellow.withValues(alpha: 0.2),
                    borderRadius: DuberRadii.borderPill,
                    border:
                        Border.all(color: AppColors.marigoldYellow, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.accessibility_new_rounded,
                        color: AppColors.marigoldYellow,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Accessibility First',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.marigoldYellow,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        description,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.warmGrey300,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.marigoldYellow,
                      size: 24,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Trip Completed feedback card from Design System v1.0.
class DuberTripCompletedCard extends StatelessWidget {
  const DuberTripCompletedCard({
    super.key,
    this.driverName = 'Kofi',
    this.fareEarned,
    this.onDismiss,
  });

  final String driverName;
  final double? fareEarned;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onDismiss != null,
      label: 'Trip completed. Tap to continue to available rides.',
      child: GestureDetector(
        onTap: onDismiss,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.mintTint,
            borderRadius: DuberRadii.borderCard,
            border: Border.all(color: AppColors.mintGreen, width: 1.5),
            boxShadow: DuberShadows.elevation1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.mintGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Trip Completed',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mintGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (fareEarned != null)
                    Text(
                      '+ GHS ${fareEarned!.toStringAsFixed(2)}',
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.mintGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Well done, $driverName!',
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'You\'ve completed the trip safely. Tap here to continue.',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.ink.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trip Canceled feedback card from Design System v1.0.
class DuberTripCanceledCard extends StatelessWidget {
  const DuberTripCanceledCard({
    super.key,
    this.reason = 'The rider canceled the trip.',
    this.onAction,
  });

  final String reason;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.coralTint,
        borderRadius: DuberRadii.borderCard,
        border: Border.all(color: AppColors.coralRed, width: 1.5),
        boxShadow: DuberShadows.elevation1,
      ),
      child: InkWell(
        onTap: onAction,
        borderRadius: DuberRadii.borderCard,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.coralRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.priority_high_rounded,
                color: AppColors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trip Canceled',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.coralRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reason,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'You can now look for a new request.',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.coralRed,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.coralRed,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
