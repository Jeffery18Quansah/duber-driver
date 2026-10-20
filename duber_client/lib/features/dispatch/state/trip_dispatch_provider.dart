import 'dart:async';
import 'package:duber_client/features/trip/state/active_trip_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TripDispatchState {
  const TripDispatchState({
    this.secondsRemaining = 20,
    this.isActive = false,
  });

  final int secondsRemaining;
  final bool isActive;

  bool get isUrgent => secondsRemaining <= 5;
}

class TripDispatchNotifier extends StateNotifier<TripDispatchState> {
  TripDispatchNotifier(this.ref) : super(const TripDispatchState());

  final Ref ref;
  Timer? _countdownTimer;

  void startCountdown({int seconds = 20}) {
    _countdownTimer?.cancel();
    state = TripDispatchState(secondsRemaining: seconds, isActive: true);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.secondsRemaining <= 1) {
        timer.cancel();
        state = const TripDispatchState(secondsRemaining: 0, isActive: false);
        // Timeout -> decline offer
        ref.read(activeTripProvider.notifier).declineOffer();
      } else {
        state = TripDispatchState(
          secondsRemaining: state.secondsRemaining - 1,
          isActive: true,
        );
      }
    });
  }

  void stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    state = const TripDispatchState(secondsRemaining: 20, isActive: false);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}

final tripDispatchProvider =
    StateNotifierProvider<TripDispatchNotifier, TripDispatchState>(
  (ref) => TripDispatchNotifier(ref),
);
