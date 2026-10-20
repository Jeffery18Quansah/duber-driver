import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_theme.dart';
import 'package:duber_client/features/home/state/driver_status_provider.dart';
import 'package:duber_client/features/trip/state/active_trip_provider.dart';
import 'package:duber_client/features/trip/presentation/widgets/arrival_handshake_card.dart';
import 'package:duber_client/main.dart';
import 'package:duber_client/shared/widgets/duber_accessibility_banner.dart';
import 'package:duber_client/shared/widgets/duber_button.dart';
import 'package:duber_client/shared/widgets/duber_secret_code_card.dart';
import 'package:duber_client/shared/widgets/duber_status_chip.dart';
import 'package:duber_client/shared/widgets/duber_trip_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Duber Design System Tokens', () {
    test('uses the bundled Outfit typeface in the app theme', () {
      expect(AppTheme.theme.textTheme.bodyMedium?.fontFamily, 'Outfit');
    });

    test('exact brand color hex values match specification', () {
      expect(AppColors.duberBlue.toARGB32(), equals(0xFF007BFF));
      expect(AppColors.limeGreen.toARGB32(), equals(0xFFA3E635));
      expect(AppColors.marigoldYellow.toARGB32(), equals(0xFFFFC82C));
      expect(AppColors.coralRed.toARGB32(), equals(0xFFFF6B6B));
      expect(AppColors.mintGreen.toARGB32(), equals(0xFF10B981));
      expect(AppColors.lavender.toARGB32(), equals(0xFFA78BFA));
      expect(AppColors.ink.toARGB32(), equals(0xFF0F172A));
      expect(AppColors.warmGrey700.toARGB32(), equals(0xFF6B7280));
      expect(AppColors.warmGrey300.toARGB32(), equals(0xFFD1D5DB));
      expect(AppColors.ivory.toARGB32(), equals(0xFFFAF9F6));
      expect(AppColors.white.toARGB32(), equals(0xFFFFFFFF));
    });
  });

  group('Shared Reusable Widgets', () {
    testWidgets('renders DuberButton with primary lime styling',
        (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DuberButton.primary(
              label: 'Go Online',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Go Online'), findsOneWidget);
      await tester.tap(find.text('Go Online'));
      expect(pressed, isTrue);
    });

    testWidgets('renders DuberStatusChip variants', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DuberStatusChip.online(),
                DuberStatusChip.offline(),
                DuberStatusChip.accessibility(),
                DuberStatusChip.verified(),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Online'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.text('Accessibility'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
    });

    testWidgets('renders DuberAccessibilityBanner', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DuberAccessibilityBanner(),
          ),
        ),
      );

      expect(find.text('Passenger is visually impaired'), findsOneWidget);
    });

    testWidgets('renders DuberSecretCodeCard and confirms code',
        (tester) async {
      bool confirmed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DuberSecretCodeCard(
              secretCodeWord: 'Blue Mango',
              isConfirmed: false,
              onConfirmCode: () => confirmed = true,
            ),
          ),
        ),
      );

      expect(find.text('BLUE MANGO'), findsOneWidget);
      expect(find.text('I heard the code'), findsOneWidget);

      await tester.tap(find.text('I heard the code'));
      expect(confirmed, isTrue);
    });

    testWidgets('renders DuberTripCard with fare and route', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DuberTripCard(
              pickupName: 'Ridge Hospital OPD',
              destinationName: 'Accra Mall',
              fare: 35.0,
            ),
          ),
        ),
      );

      expect(find.text('Ride Offer'), findsOneWidget);
      expect(find.text('GHS 35.00'), findsOneWidget);
      expect(find.text('Ridge Hospital OPD (Pickup)'), findsOneWidget);
      expect(find.text('Accra Mall (Drop-off)'), findsOneWidget);
    });
  });

  group('Main Driver Application Flow', () {
    testWidgets('renders driver home screen and toggles availability',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeTripProvider.overrideWith(_FakeActiveTripNotifier.new),
          ],
          child: const MainApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Initial Offline State
      expect(find.text('Go Online'), findsOneWidget);

      // Toggle to Online
      await tester.tap(find.text('Go Online'));
      await tester.pumpAndSettle();

      // Verify Online State
      expect(find.text('Online'), findsOneWidget);
      expect(find.text('Go Offline'), findsOneWidget);

      // Toggle back to Offline
      await tester.tap(find.text('Go Offline'));
      await tester.pumpAndSettle();

      expect(find.text('Go Online'), findsOneWidget);
    });

    testWidgets('arrival handshake card renders checklist and verification',
        (tester) async {
      bool tripStarted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ArrivalHandshakeCard(
              secretCodeWord: 'Blue Mango',
              riderName: 'David Mensah',
              hasArrived: true,
              isCodeVerified: true,
              onMarkArrived: () {},
              onConfirmCode: () {},
              onStartTrip: () => tripStarted = true,
            ),
          ),
        ),
      );

      expect(find.text('Rider: David Mensah'), findsOneWidget);
      expect(find.text('AUDIO SAFETY PROTOCOL'), findsOneWidget);
      expect(find.text('SLIDE TO START TRIP'), findsOneWidget);

      await tester.tap(find.text('SLIDE TO START TRIP'));
      expect(tripStarted, isTrue);
    });
  });
}

class _FakeActiveTripNotifier extends ActiveTripNotifier {
  _FakeActiveTripNotifier(super.ref);

  @override
  Future<void> goOnline() async {
    state = state.copyWith(
      status: DriverTripState.onlineIdle,
      isSubmitting: false,
      isDispatchConnected: true,
    );
    ref.read(driverStatusProvider.notifier).setOnline(true);
  }

  @override
  void goOffline() {
    state = const ActiveTripState();
    ref.read(driverStatusProvider.notifier).setOnline(false);
  }
}
