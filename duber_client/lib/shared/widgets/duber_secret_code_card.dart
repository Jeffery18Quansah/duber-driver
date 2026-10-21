import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:flutter/material.dart';

/// Secret Code Verification Card from Duber Design System v1.0.
///
/// Features a Lavender (#A78BFA) tinted card, clear audio handshake instructions,
/// high-contrast secret code word, and confirmation action.
class DuberSecretCodeCard extends StatelessWidget {
  const DuberSecretCodeCard({
    super.key,
    required this.secretCodeWord,
    required this.onConfirmCode,
    this.isConfirmed = false,
  });

  final String secretCodeWord;
  final VoidCallback onConfirmCode;
  final bool isConfirmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isConfirmed ? AppColors.mintTint : AppColors.blueTint,
        borderRadius: DuberRadii.borderCard,
        border: Border.all(
          color: isConfirmed
              ? AppColors.mintGreen
              : AppColors.duberBlue.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isConfirmed ? AppColors.mintGreen : AppColors.duberBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isConfirmed
                      ? Icons.check_circle_rounded
                      : Icons.record_voice_over_rounded,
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
                      isConfirmed
                          ? 'Audio Handshake Confirmed'
                          : 'Confirm with audio code',
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 16,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isConfirmed
                          ? 'Rider identity verified safely with code word.'
                          : 'Listen for the horn signal and ask for the secret code word from the rider.',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.75),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Code Display Box
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: DuberRadii.borderMd,
              border: Border.all(
                color:
                    isConfirmed ? AppColors.mintGreen : AppColors.warmGrey300,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'SECRET CODE WORD',
                  style: AppTextStyles.micro.copyWith(
                    color: AppColors.warmGrey700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  secretCodeWord.toUpperCase(),
                  style: AppTextStyles.codeWord.copyWith(
                    color: isConfirmed ? AppColors.mintGreen : AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!isConfirmed)
            ElevatedButton.icon(
              onPressed: onConfirmCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.duberBlue,
                foregroundColor: AppColors.white,
                elevation: 1,
                minimumSize: const Size(double.infinity, 44),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(
                Icons.check_rounded,
                size: 18,
                color: AppColors.white,
              ),
              label: const Text(
                'I heard the code',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified_rounded,
                      color: AppColors.mintGreen, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Verified with Rider',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.mintGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
