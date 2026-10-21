import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:duber_client/shared/widgets/duber_button.dart';
import 'package:duber_client/shared/widgets/duber_secret_code_card.dart';
import 'package:duber_client/shared/widgets/duber_slide_action.dart';
import 'package:flutter/material.dart';

/// Arrival and Audio Safety Handshake Drawer Sheet.
///
/// Follows Duber Design System v1.0 and AGENTS.md:
/// - Consistent top drag handle and 28px rounded top sheet container
/// - Live status indicator (En Route / At Landmark)
/// - Clean rider profile and spoken landmark guidance block
/// - State A: Prominent Lime "I HAVE ARRIVED" button
/// - State B: Audio safety protocol checklist + secret code verification + slide to start
class ArrivalHandshakeCard extends StatelessWidget {
  const ArrivalHandshakeCard({
    super.key,
    required this.secretCodeWord,
    required this.riderName,
    required this.hasArrived,
    required this.isCodeVerified,
    this.landmarkNotes,
    this.isSubmitting = false,
    required this.onMarkArrived,
    required this.onConfirmCode,
    required this.onStartTrip,
  });

  final String secretCodeWord;
  final String riderName;
  final String? landmarkNotes;
  final bool hasArrived;
  final bool isCodeVerified;
  final bool isSubmitting;
  final VoidCallback onMarkArrived;
  final VoidCallback onConfirmCode;
  final VoidCallback onStartTrip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: DuberShadows.sheet,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ─── Drag Handle ─────────────────────────────────────────
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.warmGrey300,
                borderRadius: DuberRadii.borderPill,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ─── Header: Sheet Title + Context Pill ──────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: hasArrived
                            ? AppColors.marigoldYellow
                            : AppColors.duberBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      hasArrived ? 'Arrival & Handshake' : 'En Route to Pickup',
                      style: AppTextStyles.heading,
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        hasArrived ? AppColors.yellowTint : AppColors.blueTint,
                    borderRadius: DuberRadii.borderPill,
                    border: Border.all(
                      color: hasArrived
                          ? AppColors.marigoldYellow
                          : AppColors.duberBlue.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    hasArrived ? 'At Landmark' : 'Navigating',
                    style: AppTextStyles.caption.copyWith(
                      color: hasArrived ? AppColors.ink : AppColors.duberBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ─── Content ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Rider Profile Card
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.ivory,
                    borderRadius: DuberRadii.borderCard,
                    border: Border.all(color: AppColors.warmGrey300, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: AppColors.blueTint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppColors.duberBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rider: $riderName',
                              style: AppTextStyles.h3.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hasArrived
                                  ? 'Perform audio verification protocol'
                                  : 'Follow map route to pickup landmark',
                              style: AppTextStyles.caption.copyWith(
                                color: hasArrived
                                    ? AppColors.ink
                                    : AppColors.warmGrey700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                if (!hasArrived) ...[
                  if (landmarkNotes != null && landmarkNotes!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.yellowTint,
                        borderRadius: DuberRadii.borderMd,
                        border: Border.all(
                          color: AppColors.marigoldYellow,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.record_voice_over_rounded,
                            color: AppColors.ink,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PICKUP NOTES',
                                  style: AppTextStyles.micro.copyWith(
                                    letterSpacing: 0.8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  landmarkNotes!,
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.ink,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Action: Primary arrival button (Lime Green)
                  DuberButton(
                    label: isSubmitting
                        ? 'SENDING ARRIVAL...'
                        : 'I HAVE ARRIVED',
                    onPressed: isSubmitting ? null : onMarkArrived,
                    isLoading: isSubmitting,
                    variant: DuberButtonVariant.primary,
                    height: 52,
                    icon: const Icon(Icons.location_on_rounded, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Notifies passenger that you have reached the landmark',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.warmGrey700,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                ] else ...[
                  // Handshake Protocol Checklist
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.yellowTint,
                      borderRadius: DuberRadii.borderMd,
                      border:
                          Border.all(color: AppColors.marigoldYellow, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.volume_up_rounded,
                              color: AppColors.ink,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'AUDIO SAFETY PROTOCOL',
                              style: AppTextStyles.micro.copyWith(
                                color: AppColors.ink,
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const _HandshakeStepItem(
                          step: '1',
                          text: 'Tap soft horn twice to signal car position.',
                        ),
                        const SizedBox(height: 4),
                        _HandshakeStepItem(
                          step: '2',
                          text: 'State "$riderName" aloud when greeting.',
                        ),
                        const SizedBox(height: 4),
                        const _HandshakeStepItem(
                          step: '3',
                          text: 'Ask rider for their secret code word.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Secret Code Word Verification Card
                  DuberSecretCodeCard(
                    secretCodeWord: secretCodeWord,
                    isConfirmed: isCodeVerified,
                    onConfirmCode: onConfirmCode,
                  ),
                  const SizedBox(height: 12),

                  // Slide to start trip
                  if (isCodeVerified)
                    DuberSlideAction(
                      label: 'SLIDE TO START TRIP',
                      onSlideComplete: onStartTrip,
                      sliderColor: AppColors.googleGreen,
                      thumbColor: AppColors.white,
                      textColor: AppColors.white,
                      enabled: !isSubmitting,
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      child: Text(
                        'Please verify secret code word before starting trip',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.warmGrey700,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HandshakeStepItem extends StatelessWidget {
  const _HandshakeStepItem({required this.step, required this.text});

  final String step;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.ink,
            shape: BoxShape.circle,
          ),
          child: Text(
            step,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(
              color: AppColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
