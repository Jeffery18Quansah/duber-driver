import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:flutter/material.dart';

/// Trip Offer and Fare card from Duber Design System v1.0.
class DuberTripCard extends StatelessWidget {
  const DuberTripCard({
    super.key,
    required this.pickupName,
    required this.destinationName,
    required this.fare,
    this.distance = '2.4 km',
    this.duration = '7 min',
    this.landmarkNotes,
    this.isBlindPassenger = true,
    this.onTap,
  });

  final String pickupName;
  final String destinationName;
  final double fare;
  final String distance;
  final String duration;
  final String? landmarkNotes;
  final bool isBlindPassenger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: DuberRadii.borderCard,
        border: Border.all(color: AppColors.warmGrey300, width: 1),
        boxShadow: DuberShadows.elevation1,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: DuberRadii.borderCard,
        child: InkWell(
          onTap: onTap,
          borderRadius: DuberRadii.borderCard,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top row: Car icon + Ride Offer title + Fare
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.blueTint,
                        borderRadius: DuberRadii.borderMd,
                      ),
                      child: const Icon(
                        Icons.directions_car_rounded,
                        color: AppColors.duberBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ride Offer',
                            style: AppTextStyles.h3,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$distance • $duration',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.warmGrey700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'GHS ${fare.toStringAsFixed(2)}',
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.duberBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.duberBlue,
                          size: 22,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Route visualization
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.mintGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 26,
                          color: AppColors.warmGrey300,
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.coralRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$pickupName (Pickup)',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '$destinationName (Drop-off)',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isBlindPassenger) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.yellowTint,
                      borderRadius: DuberRadii.borderMd,
                      border: Border.all(
                        color: AppColors.marigoldYellow.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.marigoldYellow.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.accessibility_new_rounded,
                            color: Color(0xFFB06000),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Passenger is visually impaired',
                                style: AppTextStyles.caption.copyWith(
                                  color: const Color(0xFFB06000),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                landmarkNotes ??
                                    'Please follow the audio handshake.',
                                style: AppTextStyles.micro.copyWith(
                                  color: AppColors.warmGrey700,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
