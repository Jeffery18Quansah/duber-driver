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

/// Elevated, accessible Incoming Ride Offer Modal Sheet.
///
/// Follows AGENTS.md Screen 2 and Duber Design System v1.0:
/// - Desktop and mobile responsive (max 480px width)
/// - Bold accessibility alert banner first: PASSENGER IS BLIND / VISUALLY IMPAIRED
/// - Spoken landmark instructions prominently rendered with quotation styling
/// - Fare amount in display Outfit typography with trip statistics
/// - Dynamic countdown button in lime, shifting to marigold yellow when <= 5s
/// - Clean, quiet decline action (no distracting red boxes)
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
    final isUrgent = dispatchState.isUrgent;

    return Semantics(
      namesRoute: true,
      label: 'Incoming ride offer',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.90,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: DuberShadows.sheet,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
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

                  // ─── Header: Offer Title + Live Timer Chip ──────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: isUrgent
                                    ? AppColors.marigoldYellow
                                    : AppColors.limeGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'New Ride Offer',
                              style: AppTextStyles.heading,
                            ),
                          ],
                        ),
                        // Live Countdown Pill
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isUrgent
                                ? AppColors.yellowTint
                                : AppColors.blueTint,
                            borderRadius: DuberRadii.borderPill,
                            border: Border.all(
                              color: isUrgent
                                  ? AppColors.marigoldYellow
                                  : AppColors.duberBlue.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isUrgent
                                    ? Icons.timer_outlined
                                    : Icons.schedule_rounded,
                                size: 14,
                                color: isUrgent
                                    ? AppColors.ink
                                    : AppColors.duberBlue,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${seconds}s remaining',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isUrgent
                                      ? AppColors.ink
                                      : AppColors.duberBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ─── Scrollable Content ──────────────────────────────────
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Accessibility Alert Banner (First & Unmissable)
                          const DuberAccessibilityBanner(
                            title: 'PASSENGER IS BLIND / VISUALLY IMPAIRED',
                            subtitle:
                                'Follow audio handshake protocol. Confirm code on arrival.',
                            showTrailingArrow: false,
                          ),
                          const SizedBox(height: 16),

                          // 2. Fare & Economics Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.ivory,
                              borderRadius: DuberRadii.borderCard,
                              border: Border.all(
                                color: AppColors.warmGrey300,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                      'GHS ${widget.offer.fare.toStringAsFixed(2)}',
                                      style: AppTextStyles.display.copyWith(
                                        fontSize: 28,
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
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: const BoxDecoration(
                                        color: AppColors.blueTint,
                                        borderRadius: DuberRadii.borderPill,
                                      ),
                                      child: Text(
                                        '${widget.offer.distance} • ${widget.offer.durationMinutes} min',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.duberBlue,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.offer.paymentMethod,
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
                          const SizedBox(height: 14),

                          // 3. Spoken Pickup Landmark Guidance (Key Feature)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.yellowTint,
                              borderRadius: DuberRadii.borderMd,
                              border: Border.all(
                                color: AppColors.marigoldYellow,
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: AppColors.marigoldYellow,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.record_voice_over_rounded,
                                        color: AppColors.ink,
                                        size: 15,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'PICKUP LANDMARK & INSTRUCTIONS',
                                      style: AppTextStyles.micro.copyWith(
                                        color: AppColors.ink,
                                        letterSpacing: 0.9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  widget.offer.pickupName,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: DuberRadii.borderSm,
                                    border: Border.all(
                                      color: AppColors.marigoldYellow
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '“ ',
                                        style: TextStyle(
                                          color: AppColors.marigoldYellow,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          height: 1,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          widget.offer.landmarkNotes,
                                          style: AppTextStyles.body.copyWith(
                                            color: AppColors.ink,
                                            fontWeight: FontWeight.w500,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 4. Route Stepper
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: DuberRadii.borderMd,
                              border: Border.all(
                                color: AppColors.warmGrey300,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    const SizedBox(height: 2),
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
                                      height: 28,
                                      color: AppColors.warmGrey300,
                                    ),
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        color: AppColors.duberBlue,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                      const SizedBox(height: 16),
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
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // ─── Bottom Actions (Accept & Decline) ───────────────────
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        top: BorderSide(
                          color: AppColors.warmGrey300,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Accept Button
                        DuberButton(
                          label: tripState.isSubmitting
                              ? 'ACCEPTING RIDE...'
                              : 'ACCEPT RIDE (${seconds}s)',
                          onPressed: () {
                            ref
                                .read(tripDispatchProvider.notifier)
                                .stopCountdown();
                            ref.read(activeTripProvider.notifier).acceptOffer();
                          },
                          isLoading: tripState.isSubmitting,
                          variant: DuberButtonVariant.primary,
                          height: 54,
                          trailingIcon:
                              const Icon(Icons.arrow_forward_rounded, size: 20),
                        ),
                        const SizedBox(height: 8),

                        // Decline Button (Clean text action, strictly no red box)
                        TextButton(
                          onPressed: tripState.isSubmitting
                              ? null
                              : () {
                                  ref
                                      .read(tripDispatchProvider.notifier)
                                      .stopCountdown();
                                  ref
                                      .read(activeTripProvider.notifier)
                                      .declineOffer();
                                },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.warmGrey700,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            minimumSize: const Size(double.infinity, 36),
                          ),
                          child: Text(
                            'Decline Offer',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.warmGrey700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
