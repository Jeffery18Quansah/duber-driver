import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/constants/app_assets.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:duber_client/features/dispatch/presentation/incoming_offer_sheet.dart';
import 'package:duber_client/features/home/state/driver_status_provider.dart';
import 'package:duber_client/features/trip/presentation/en_route_screen.dart';
import 'package:duber_client/features/trip/state/active_trip_provider.dart';
import 'package:duber_client/shared/widgets/duber_feedback_cards.dart';
import 'package:duber_client/shared/widgets/duber_map_view.dart';
import 'package:duber_client/shared/widgets/duber_slide_action.dart';
import 'package:duber_client/shared/widgets/duber_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Elevated Duber Driver Home Screen.
///
/// Features:
/// 1. Top Navbar: Branded official Duber logo on the top-left, interactive actions,
///    and the signature pill-style Online/Offline status indicator on the top-right
///    (using the design system pill style, NOT the lime color).
/// 2. Vector Map Canvas: Production-grade Greater Accra map with organic roads and landmarks.
/// 3. Availability CTA: A focused swipable control to go online/offline.
/// 4. Micro transitions and animations throughout.
class HomeMapScreen extends ConsumerStatefulWidget {
  const HomeMapScreen({super.key});

  @override
  ConsumerState<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends ConsumerState<HomeMapScreen> {
  @override
  Widget build(BuildContext context) {
    ref.listen<ActiveTripState>(activeTripProvider, (previous, next) {
      final message = next.errorMessage;
      if (message == null || message == previous?.errorMessage) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.ink,
            content: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.white),
            ),
          ),
        );
    });

    final tripState = ref.watch(activeTripProvider);
    final driverStatus = ref.watch(driverStatusProvider);
    final isOnline = tripState.isOnline;

    final hasActiveTrip = tripState.status == DriverTripState.enRouteToPickup ||
        tripState.status == DriverTripState.arrivedVerifying ||
        tripState.status == DriverTripState.tripInProgress;

    if (hasActiveTrip) {
      return const AnimatedSwitcher(
        duration: Duration(milliseconds: 280),
        child: EnRouteScreen(key: ValueKey('en-route')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: Stack(
        children: [
          // ─── 1. Base Layer: Production Vector Map ───────────────────────
          Positioned.fill(
            child: DuberMapView(
              pickupName: 'Ridge Hospital OPD Gate',
              destinationName: 'Accra Mall',
              driverLat: tripState.driverLat,
              driverLng: tripState.driverLng,
              showRoute: isOnline,
            ),
          ),

          // ─── 2. Top Navbar Area ──────────────────────────────────────────
          // Top Left: App Logo (big & visible)
          // Top Right: Online Status Pill (design system pill style, NOT lime)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: _TopNavbar(
                isOnline: isOnline,
                isDispatchConnected: tripState.isDispatchConnected,
              ),
            ),
          ),

          // ─── 3. Feedback State Overlays (Completed / Canceled) ───────────
          if (tripState.status == DriverTripState.tripCompleted)
            Positioned(
              left: 16,
              right: 16,
              bottom: 120,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: DuberTripCompletedCard(
                    driverName: driverStatus.driverName,
                    fareEarned: tripState.currentOffer?.fare,
                    onDismiss: () =>
                        ref.read(activeTripProvider.notifier).resetToIdle(),
                  ),
                ),
              ),
            )
          else if (tripState.status == DriverTripState.tripCanceled)
            Positioned(
              left: 16,
              right: 16,
              bottom: 120,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: DuberTripCanceledCard(
                    reason: tripState.cancelReason ??
                        'The rider canceled the trip.',
                    onAction: () =>
                        ref.read(activeTripProvider.notifier).resetToIdle(),
                  ),
                ),
              ),
            ),

          // ─── 4. Availability CTA ───────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: _AvailabilityCta(
                isOnline: isOnline,
                isSubmitting: tripState.isSubmitting,
                onToggleAvailability: () =>
                    ref.read(activeTripProvider.notifier).toggleAvailability(),
              ),
            ),
          ),

          // ─── 5. Incoming Offer Sheet Overlay ────────────────────────────
          if (tripState.status == DriverTripState.offerReceived &&
              tripState.currentOffer != null)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.ink.withValues(alpha: 0.42),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: IncomingOfferSheet(
                    offer: tripState.currentOffer!,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TOP NAVBAR: Logo (Left) & Status Pill (Right)
// ─────────────────────────────────────────────────────────────────────────────
class _TopNavbar extends StatelessWidget {
  const _TopNavbar({
    required this.isOnline,
    required this.isDispatchConnected,
  });

  final bool isOnline;
  final bool isDispatchConnected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.white,
            boxShadow: DuberShadows.elevation1,
          ),
          child: Row(
            children: [
              SizedBox(width: compact ? 0 : 48),
              const Spacer(),
              Image.asset(
                AppAssets.duberLogo,
                width: compact ? 112 : null,
                height: compact ? 44 : 58,
                fit: BoxFit.contain,
                semanticLabel: 'Duber logo',
              ),
              const Spacer(),
              if (!isOnline)
                const DuberStatusChip.offline()
              else if (!isDispatchConnected)
                const DuberStatusChip.offline(label: 'Reconnecting')
              else
                const DuberStatusChip.online(),
            ],
          ),
        );
      },
    );
  }
}

class _AvailabilityCta extends StatelessWidget {
  const _AvailabilityCta({
    required this.isOnline,
    required this.isSubmitting,
    required this.onToggleAvailability,
  });

  final bool isOnline;
  final bool isSubmitting;
  final VoidCallback onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: isSubmitting
          ? const DuberSlideAction(
              label: 'Connecting to dispatch...',
              onSlideComplete: _doNothing,
              enabled: false,
              sliderColor: AppColors.warmGrey300,
              thumbColor: AppColors.ink,
              textColor: AppColors.ink,
              height: 54,
            )
          : isOnline
              ? DuberSlideAction(
                  label: 'Go Offline',
                  sliderColor: AppColors.ink,
                  thumbColor: AppColors.white,
                  textColor: AppColors.white,
                  thumbIcon: Icons.power_settings_new_rounded,
                  height: 54,
                  onSlideComplete: onToggleAvailability,
                )
              : DuberSlideAction(
                  label: 'Go Online',
                  sliderColor: AppColors.limeGreen,
                  thumbColor: AppColors.ink,
                  textColor: AppColors.ink,
                  height: 54,
                  onSlideComplete: onToggleAvailability,
                ),
    );
  }

  static void _doNothing() {}
}
