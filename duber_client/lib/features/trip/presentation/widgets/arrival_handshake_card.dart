import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:duber_client/shared/widgets/duber_button.dart';
import 'package:duber_client/shared/widgets/duber_secret_code_card.dart';
import 'package:duber_client/shared/widgets/duber_slide_action.dart';
import 'package:flutter/material.dart';

/// Arrival and Audio Safety Handshake Card.
///
/// Implements the core safety protocol:
/// 1. Tapping "I HAVE ARRIVED" fires POST /trips/:id/arrived
/// 2. Audio instructions: sound soft double horn, state rider's name
/// 3. Confirm rider's secret code word ("Blue Mango")
/// 4. Slide to start trip
class ArrivalHandshakeCard extends StatelessWidget {
  const ArrivalHandshakeCard({
    super.key,
    required this.secretCodeWord,
    required this.riderName,
    required this.hasArrived,
    required this.isCodeVerified,
    this.isSubmitting = false,
    required this.onMarkArrived,
    required this.onConfirmCode,
    required this.onStartTrip,
  });

  final String secretCodeWord;
  final String riderName;
  final bool hasArrived;
  final bool isCodeVerified;
  final bool isSubmitting;
  final VoidCallback onMarkArrived;
  final VoidCallback onConfirmCode;
  final VoidCallback onStartTrip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: DuberRadii.borderCard,
        boxShadow: DuberShadows.elevation2,
        border: Border.all(color: AppColors.warmGrey300, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Rider info header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.blueTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.duberBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rider: $riderName',
                      style: AppTextStyles.h3.copyWith(fontSize: 17),
                    ),
                    Text(
                      hasArrived
                          ? 'At pickup location • Performing handshake'
                          : 'En route to pickup landmark',
                      style: AppTextStyles.caption.copyWith(
                        color: hasArrived
                            ? AppColors.mintGreen
                            : AppColors.warmGrey700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // If not arrived yet, prominent "I HAVE ARRIVED" button
          if (!hasArrived) ...[
            DuberButton.secondary(
              label: isSubmitting ? 'SENDING ARRIVAL' : 'I HAVE ARRIVED',
              onPressed: isSubmitting ? null : onMarkArrived,
              isLoading: isSubmitting,
              height: 52,
              icon: const Icon(Icons.location_on_rounded),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Notifies passenger that you have reached the landmark',
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
            ),
          ] else ...[
            // Handshake Protocol Checklist
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.yellowTint,
                borderRadius: DuberRadii.borderMd,
                border: Border.all(color: AppColors.marigoldYellow, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.volume_up_rounded,
                        color: AppColors.ink,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'AUDIO SAFETY PROTOCOL',
                        style: AppTextStyles.micro.copyWith(
                          color: AppColors.ink,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const _HandshakeStepItem(
                    step: '1',
                    text: 'Tap soft horn twice to signal car position.',
                  ),
                  const SizedBox(height: 6),
                  _HandshakeStepItem(
                    step: '2',
                    text: 'State "$riderName" aloud when greeting.',
                  ),
                  const SizedBox(height: 6),
                  const _HandshakeStepItem(
                    step: '3',
                    text: 'Ask rider for their secret code word.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Secret Code Word Verification Card
            DuberSecretCodeCard(
              secretCodeWord: secretCodeWord,
              isConfirmed: isCodeVerified,
              onConfirmCode: onConfirmCode,
            ),
            const SizedBox(height: 18),

            // Slide to start trip (enabled once verified or tap to confirm)
            if (isCodeVerified)
              DuberSlideAction(
                label: 'SLIDE TO START TRIP',
                onSlideComplete: onStartTrip,
                sliderColor: AppColors.limeGreen,
                thumbColor: AppColors.ink,
                enabled: !isSubmitting,
              )
            else
              Text(
                'Please verify secret code word before starting trip',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.warmGrey700,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
          ],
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
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.ink,
            shape: BoxShape.circle,
          ),
          child: Text(
            step,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 10,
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
