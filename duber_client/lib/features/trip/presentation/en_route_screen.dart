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
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: DuberRadii.borderCard,
                    boxShadow: DuberShadows.elevation2,
                    border: Border.all(color: AppColors.warmGrey300, width: 1),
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
                          color: isInTrip ? AppColors.duberBlue : AppColors.ink,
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
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'cancel',
                            child: Text('Cancel Trip',
                                style: TextStyle(color: AppColors.coralRed)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Bottom Context Panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.62,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: isInTrip
                      ? _InTripCard(
                          offer: offer,
                          isSubmitting: tripState.isSubmitting,
                        )
                      : ArrivalHandshakeCard(
                          secretCodeWord: offer.secretCodeWord,
                          riderName: offer.riderName,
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: DuberRadii.borderCard,
        boxShadow: DuberShadows.elevation4,
        border: Border.all(color: AppColors.warmGrey300, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  borderRadius: DuberRadii.borderPill,
                  border: Border.all(color: AppColors.mintGreen, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.mintGreen, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Trip In Progress',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mintGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'GHS ${offer.fare.toStringAsFixed(2)}',
                style: AppTextStyles.h2.copyWith(
                  color: AppColors.duberBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.blueTint,
              borderRadius: DuberRadii.borderMd,
              border: Border.all(color: AppColors.warmGrey300, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.flag_rounded,
                  color: AppColors.ink,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DESTINATION',
                        style: AppTextStyles.micro.copyWith(
                          color: AppColors.warmGrey700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        offer.destinationName,
                        style: AppTextStyles.bodyLarge.copyWith(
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
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.payments_rounded,
                  color: AppColors.warmGrey700, size: 20),
              const SizedBox(width: 8),
              Text(
                'Payment: ${offer.paymentMethod}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Semantics(
            label: 'Slide to complete trip and return to available rides',
            child: DuberSlideAction(
              label: 'SLIDE TO COMPLETE TRIP',
              semanticLabel:
                  'Slide to complete trip and return to available rides',
              onSlideComplete: () =>
                  ref.read(activeTripProvider.notifier).completeTrip(),
              sliderColor: AppColors.limeGreen,
              thumbColor: AppColors.ink,
              enabled: !isSubmitting,
            ),
          ),
        ],
      ),
    );
  }
}
