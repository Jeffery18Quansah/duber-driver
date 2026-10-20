import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:duber_client/shared/widgets/duber_button.dart';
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: DuberRadii.borderCard,
        border: Border.all(color: AppColors.warmGrey300, width: 1),
        boxShadow: DuberShadows.elevation2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.mintTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.mintGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trip Completed',
                      style: AppTextStyles.h3.copyWith(fontSize: 16),
                    ),
                    Text(
                      'Well done, $driverName!',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.warmGrey700,
                      ),
                    ),
                  ],
                ),
              ),
              if (fareEarned != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.mintTint,
                    borderRadius: DuberRadii.borderPill,
                    border: Border.all(color: AppColors.mintGreen, width: 1),
                  ),
                  child: Text(
                    '+ GHS ${fareEarned!.toStringAsFixed(2)}',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.mintGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'You completed the trip safely following the accessible navigation protocol.',
            style: AppTextStyles.body.copyWith(
              color: AppColors.ink,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          DuberButton(
            label: 'CONTINUE TO AVAILABLE RIDES',
            onPressed: onDismiss,
            variant: DuberButtonVariant.primary,
            height: 48,
            trailingIcon: const Icon(Icons.arrow_forward_rounded, size: 18),
          ),
        ],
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
        color: AppColors.white,
        borderRadius: DuberRadii.borderCard,
        border: Border.all(color: AppColors.warmGrey300, width: 1),
        boxShadow: DuberShadows.elevation2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.coralTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.coralRed,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Trip Canceled',
                  style: AppTextStyles.h3.copyWith(fontSize: 16),
                ),
              ),
              if (onAction != null)
                IconButton(
                  onPressed: onAction,
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: AppColors.warmGrey700,
                  tooltip: 'Dismiss',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reason,
            style: AppTextStyles.body.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.warmGrey300, width: 1),
                shape: const RoundedRectangleBorder(
                  borderRadius: DuberRadii.borderPill,
                ),
              ),
              child: Text(
                'Return to Available Rides',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

