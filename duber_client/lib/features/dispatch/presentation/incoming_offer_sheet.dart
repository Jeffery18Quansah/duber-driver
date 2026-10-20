import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:duber_client/features/dispatch/data/trip_offer_model.dart';
import 'package:duber_client/features/dispatch/state/trip_dispatch_provider.dart';
import 'package:duber_client/features/trip/state/active_trip_provider.dart';
import 'package:duber_client/shared/widgets/duber_accessibility_banner.dart';
import 'package:duber_client/shared/widgets/duber_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Incoming Ride Offer Modal Sheet.
///
/// Follows AGENTS.md Screen 2 and Duber Design System v1.0:
/// - Looping sound alert and haptics
/// - Bold accessibility alert banner first: PASSENGER IS BLIND / VISUALLY IMPAIRED
/// - Spoken landmark notes prominently rendered
/// - Fare amount in display typography
/// - 20-second countdown button in lime (marigold yellow in last 5s)
class IncomingOfferSheet extends ConsumerStatefulWidget {
  const IncomingOfferSheet({
    super.key,
    required this.offer,
  });

  final TripOffer offer;

  @override
  ConsumerState<IncomingOfferSheet> createState() => _IncomingOfferSheetState();
}

class _IncomingOfferSheetState extends ConsumerState<IncomingOfferSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(tripDispatchProvider.notifier)
          .startCountdown(seconds: widget.offer.countdownSeconds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dispatchState = ref.watch(tripDispatchProvider);
    final tripState = ref.watch(activeTripProvider);
    final seconds = dispatchState.secondsRemaining;

    return Semantics(
      namesRoute: true,
      label: 'Incoming ride offer',
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: DuberRadii.sheetTop,
          boxShadow: DuberShadows.sheet,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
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
                const SizedBox(height: 14),

                // 1. Accessibility Alert Banner (First and unmissable)
                const DuberAccessibilityBanner(
                  title: 'PASSENGER IS BLIND / VISUALLY IMPAIRED',
                  subtitle:
                      'Follow the audio handshake. Confirm secret code on arrival.',
                  showTrailingArrow: false,
                ),
                const SizedBox(height: 16),

                // 2. Fare & Economics
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ESTIMATED FARE',
                          style: AppTextStyles.micro.copyWith(
                            color: AppColors.warmGrey700,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'GHS ${widget.offer.fare.toStringAsFixed(2)}',
                          style: AppTextStyles.display.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: const BoxDecoration(
                        color: AppColors.blueTint,
                        borderRadius: DuberRadii.borderPill,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            color: AppColors.duberBlue,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.offer.distance} • ${widget.offer.durationMinutes} min',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.duberBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3. Landmark Notes (Prominently rendered)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.yellowTint,
                    borderRadius: DuberRadii.borderMd,
                    border:
                        Border.all(color: AppColors.marigoldYellow, width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_pin,
                        color: AppColors.ink,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PICKUP LANDMARK NOTES',
                              style: AppTextStyles.micro.copyWith(
                                color: AppColors.ink,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.offer.landmarkNotes,
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.ink,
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

                // 4. Route Details
                Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.mintGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 24,
                          color: AppColors.warmGrey300,
                        ),
                        Container(
                          width: 8,
                          height: 8,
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
                            widget.offer.pickupName,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.offer.destinationName,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 5. Actions: Accept with countdown + Decline
                DuberButton(
                  label: tripState.isSubmitting
                      ? 'ACCEPTING RIDE'
                      : 'ACCEPT RIDE (${seconds}s)',
                  onPressed: () {
                    ref.read(tripDispatchProvider.notifier).stopCountdown();
                    ref.read(activeTripProvider.notifier).acceptOffer();
                  },
                  isLoading: tripState.isSubmitting,
                  variant: DuberButtonVariant.primary,
                  height: 54,
                  trailingIcon: const Icon(Icons.arrow_forward_rounded),
                ),
                const SizedBox(height: 10),
                DuberButton.tertiary(
                  label: 'Decline Offer',
                  onPressed: tripState.isSubmitting
                      ? null
                      : () {
                          ref
                              .read(tripDispatchProvider.notifier)
                              .stopCountdown();
                          ref.read(activeTripProvider.notifier).declineOffer();
                        },
                  height: 46,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
