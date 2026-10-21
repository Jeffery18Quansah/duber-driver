import 'dart:ui' show ImageFilter;

import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:duber_client/features/dispatch/data/trip_offer_model.dart';
import 'package:duber_client/features/trip/presentation/widgets/arrival_handshake_card.dart';
import 'package:duber_client/features/trip/state/active_trip_provider.dart';
import 'package:duber_client/shared/widgets/duber_map_view.dart';
import 'package:duber_client/shared/widgets/duber_slide_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// En-Route, Handshake, and In-Trip lifecycle screen.
///
/// Follows AGENTS.md Screen 3 & 4:
/// - Navigation map with pickup / destination polyline
/// - Audio safety handshake card
/// - In-trip fare & destination details
/// - Slide to complete trip
class EnRouteScreen extends ConsumerWidget {
  const EnRouteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripState = ref.watch(activeTripProvider);
    final offer = tripState.currentOffer;

    if (offer == null) {
      return const Scaffold(
        body: Center(child: Text('No active trip')),
      );
    }

    final isInTrip = tripState.status == DriverTripState.tripInProgress;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: Stack(
        children: [
          // 1. Full-screen interactive map
          Positioned.fill(
            child: DuberMapView(
              pickupName: offer.pickupName,
              destinationName: offer.destinationName,
              pickupLat: offer.pickupLat,
              pickupLng: offer.pickupLng,
              destinationLat: offer.destLat,
              destinationLng: offer.destLng,
              driverLat: tripState.driverLat,
              driverLng: tripState.driverLng,
              isEnRoute: !isInTrip,
              isInTrip: isInTrip,
            ),
          ),

          // 2. Top floating trip header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: ClipRRect(
                      borderRadius: DuberRadii.borderCard,
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.94),
                            borderRadius: DuberRadii.borderCard,
                            boxShadow: DuberShadows.elevation2,
                            border: Border.all(
                              color:
                                  AppColors.warmGrey300.withValues(alpha: 0.8),
                              width: 1,
                            ),
                          ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isInTrip
                                  ? AppColors.blueTint
                                  : AppColors.yellowTint,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isInTrip
                                  ? Icons.navigation_rounded
                                  : Icons.accessibility_new_rounded,
                              color: isInTrip
                                  ? AppColors.duberBlue
                                  : AppColors.ink,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isInTrip
                                      ? 'Driving to Destination'
                                      : 'Pickup Landmark',
                                  style: AppTextStyles.micro.copyWith(
                                    color: AppColors.warmGrey700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                Text(
                                  isInTrip
                                      ? offer.destinationName
                                      : offer.pickupName,
                                  style: AppTextStyles.h3.copyWith(fontSize: 16),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert_rounded,
                                color: AppColors.ink),
                            onSelected: (val) {
                              if (val == 'cancel') {
                                ref.read(activeTripProvider.notifier).cancelTrip(
                                      'Trip cancelled by driver.',
                                    );
                              } else if (val == 'reset') {
                                ref.read(activeTripProvider.notifier).resetToIdle();
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'reset',
                                child: Row(
                                  children: [
                                    Icon(Icons.refresh_rounded, size: 18),
                                    SizedBox(width: 8),
                                    Text('Return to Map'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'cancel',
                                child: Row(
                                  children: [
                                    Icon(Icons.close_rounded,
                                        color: AppColors.coralRed, size: 18),
                                    SizedBox(width: 8),
                                    Text('Cancel Trip',
                                        style: TextStyle(
                                            color: AppColors.coralRed)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 3. Bottom Context Drawer Sheet (Responsive Max-Width 480)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.78,
                  ),
                  child: SingleChildScrollView(
                    child: isInTrip
                        ? _InTripCard(
                            offer: offer,
                            isSubmitting: tripState.isSubmitting,
                          )
                        : ArrivalHandshakeCard(
                            secretCodeWord: offer.secretCodeWord,
                            riderName: offer.riderName,
                            landmarkNotes: offer.landmarkNotes,
                            hasArrived: tripState.hasArrived,
                            isCodeVerified: tripState.isCodeVerified,
                            isSubmitting: tripState.isSubmitting,
                            onMarkArrived: () => ref
                                .read(activeTripProvider.notifier)
                                .markArrived(),
                            onConfirmCode: () => ref
                                .read(activeTripProvider.notifier)
                                .verifySecretCode(),
                            onStartTrip: () =>
                                ref.read(activeTripProvider.notifier).startTrip(),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InTripCard extends ConsumerWidget {
  const _InTripCard({
    required this.offer,
    required this.isSubmitting,
  });

  final TripOffer offer;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.warmGrey300,
                borderRadius: DuberRadii.borderPill,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ─── Header: Title + Status Pill ─────────────────────────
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
                      decoration: const BoxDecoration(
                        color: AppColors.mintGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Trip In Progress',
                      style: AppTextStyles.heading,
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.mintTint,
                    borderRadius: DuberRadii.borderPill,
                    border: Border.all(color: AppColors.mintGreen, width: 1),
                  ),
                  child: Text(
                    'En Route',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mintGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ─── Content ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fare & Economics Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.ivory,
                    borderRadius: DuberRadii.borderCard,
                    border: Border.all(color: AppColors.warmGrey300, width: 1),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ESTIMATED FARE',
                            style: AppTextStyles.micro.copyWith(
                              color: AppColors.warmGrey700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'GHS ${offer.fare.toStringAsFixed(2)}',
                            style: AppTextStyles.display.copyWith(
                              fontSize: 26,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: const BoxDecoration(
                              color: AppColors.blueTint,
                              borderRadius: DuberRadii.borderPill,
                            ),
                            child: Text(
                              '${offer.distance} • ${offer.durationMinutes} min',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.duberBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            offer.paymentMethod,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.warmGrey700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Destination Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: DuberRadii.borderMd,
                    border: Border.all(color: AppColors.warmGrey300, width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.blueTint,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.flag_rounded,
                          color: AppColors.duberBlue,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DESTINATION',
                              style: AppTextStyles.micro.copyWith(
                                color: AppColors.warmGrey700,
                                letterSpacing: 0.9,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              offer.destinationName,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Slide to Complete
                Semantics(
                  label: 'Slide to complete trip and return to available rides',
                  child: DuberSlideAction(
                    label: 'SLIDE TO COMPLETE TRIP',
                    semanticLabel:
                        'Slide to complete trip and return to available rides',
                    onSlideComplete: () =>
                        ref.read(activeTripProvider.notifier).completeTrip(),
                    sliderColor: AppColors.googleGreen,
                    thumbColor: AppColors.white,
                    textColor: AppColors.white,
                    enabled: !isSubmitting,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
