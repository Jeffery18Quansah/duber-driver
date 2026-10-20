import 'package:duber_client/core/network/api_client.dart';
import 'package:duber_client/core/network/websocket_client.dart';
import 'package:duber_client/core/services/location_service.dart';
import 'package:duber_client/core/services/sound_service.dart';
import 'package:duber_client/features/dispatch/data/trip_offer_model.dart';
import 'package:duber_client/features/home/state/driver_status_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

enum DriverTripState {
  offline,
  onlineIdle,
  offerReceived,
  enRouteToPickup,
  arrivedVerifying,
  tripInProgress,
  tripCompleted,
  tripCanceled,
}

class ActiveTripState {
  const ActiveTripState({
    this.status = DriverTripState.offline,
    this.currentOffer,
    this.hasArrived = false,
    this.isCodeVerified = false,
    this.cancelReason,
    this.errorMessage,
    this.countdownSeconds = 20,
    this.driverLat = 5.558231,
    this.driverLng = -0.204510,
    this.isSubmitting = false,
    this.isDispatchConnected = false,
  });

  final DriverTripState status;
  final TripOffer? currentOffer;
  final bool hasArrived;
  final bool isCodeVerified;
  final String? cancelReason;
  final String? errorMessage;
  final int countdownSeconds;
  final double driverLat;
  final double driverLng;
  final bool isSubmitting;
  final bool isDispatchConnected;

  bool get isOnline => status != DriverTripState.offline;

  ActiveTripState copyWith({
    DriverTripState? status,
    TripOffer? currentOffer,
    bool clearCurrentOffer = false,
    bool? hasArrived,
    bool? isCodeVerified,
    String? cancelReason,
    String? errorMessage,
    bool clearCancelReason = false,
    int? countdownSeconds,
    double? driverLat,
    double? driverLng,
    bool? isSubmitting,
    bool? isDispatchConnected,
    bool clearErrorMessage = false,
  }) {
    return ActiveTripState(
      status: status ?? this.status,
      currentOffer:
          clearCurrentOffer ? null : (currentOffer ?? this.currentOffer),
      hasArrived: hasArrived ?? this.hasArrived,
      isCodeVerified: isCodeVerified ?? this.isCodeVerified,
      cancelReason:
          clearCancelReason ? null : (cancelReason ?? this.cancelReason),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      driverLat: driverLat ?? this.driverLat,
      driverLng: driverLng ?? this.driverLng,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isDispatchConnected: isDispatchConnected ?? this.isDispatchConnected,
    );
  }
}

class ActiveTripNotifier extends StateNotifier<ActiveTripState> {
  ActiveTripNotifier(this.ref) : super(const ActiveTripState()) {
    _initServices();
  }

  final Ref ref;
  late final ApiClient _apiClient;
  late final DriverWebSocketService _wsService;
  late final DriverLocationService _locationService;
  late final SoundService _soundService;
  late final StreamSubscription<Map<String, dynamic>> _eventSubscription;
  late final StreamSubscription<String> _connectionErrorSubscription;
  late final StreamSubscription<String> _dispatchWarningSubscription;

  void _initServices() {
    _apiClient = ApiClient();
    _wsService = DriverWebSocketService();
    _locationService = DriverLocationService();
    _soundService = SoundService();

    // Listen to WebSocket events
    _eventSubscription = _wsService.events.listen(_handleWebSocketEvent);
    _connectionErrorSubscription = _wsService.connectionErrors.listen(
      (message) {
        if (state.status != DriverTripState.offline) {
          state = state.copyWith(
            isDispatchConnected: false,
            errorMessage: message,
          );
        }
      },
    );
    _dispatchWarningSubscription = _wsService.dispatchWarnings.listen(
      (message) => state = state.copyWith(errorMessage: message),
    );
  }

  void _handleWebSocketEvent(Map<String, dynamic> event) {
    final eventName = event['event'] as String? ??
        event['type'] as String? ??
        event['name'] as String?;
    final data =
        _asJsonMap(event['data']) ?? _asJsonMap(event['payload']) ?? event;
    if (eventName == 'connection:ready') {
      state = state.copyWith(
        isDispatchConnected: true,
        clearErrorMessage: true,
      );
    } else if (eventName == 'trip:offer') {
      unawaited(_receiveOffer(data));
    } else if (eventName == 'trip:assigned') {
      final currentOffer = state.currentOffer;
      if (currentOffer == null) return;

      final assignedTripId =
          data['tripId'] as String? ?? data['trip_id'] as String?;
      if (assignedTripId != null && assignedTripId != currentOffer.tripId) {
        return;
      }
      final riderName =
          data['riderName'] as String? ?? data['rider_name'] as String?;
      final secretCodeWord = data['secretCodeWord'] as String? ??
          data['secret_code_word'] as String?;
      state = state.copyWith(
        currentOffer: currentOffer.copyWith(
          riderName: riderName,
          secretCodeWord: secretCodeWord,
        ),
      );
    }
  }

  Future<void> _receiveOffer(Map<String, dynamic> data) async {
    try {
      receiveOffer(TripOffer.fromJson(data));
    } on FormatException {
      final trip =
          _asJsonMap(data['trip']) ?? _asJsonMap(data['offer']) ?? data;
      final tripId = trip['tripId'] as String? ??
          trip['trip_id'] as String? ??
          trip['id'] as String?;
      if (tripId == null || tripId.isEmpty) {
        state = state.copyWith(
          errorMessage:
              'Duber sent a trip offer without a trip ID. Check dispatch event data.',
        );
        return;
      }

      try {
        final details = await _apiClient.getTrip(tripId);
        final offer = TripOffer.fromJson(details);
        if (state.status == DriverTripState.onlineIdle) {
          receiveOffer(offer);
        }
      } catch (error) {
        if (state.status == DriverTripState.onlineIdle) {
          state = state.copyWith(
            errorMessage:
                'A trip offer arrived, but its details could not be loaded. '
                '${ApiClient.userMessageFor(error)}',
          );
        }
      }
    }
  }

  Map<String, dynamic>? _asJsonMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  // --- State Transitions ---

  /// Toggle Online/Offline
  void toggleAvailability() {
    if (state.status == DriverTripState.offline) {
      unawaited(goOnline());
    } else {
      goOffline();
    }
  }

  Future<void> goOnline() async {
    if (state.status != DriverTripState.offline || state.isSubmitting) return;
    state = state.copyWith(
      isSubmitting: true,
      clearErrorMessage: true,
    );

    try {
      await _locationService.startTracking(
        onPosition: (Position pos) {
          if (!state.isSubmitting && state.status == DriverTripState.offline) {
            return;
          }
          state = state.copyWith(
            driverLat: pos.latitude,
            driverLng: pos.longitude,
          );
        },
        onPing: (lat, lng, bearing) {
          if (state.status == DriverTripState.offline) return;
          _wsService.sendLocation(lat, lng, bearing);
        },
        onError: (message) {
          if (state.status == DriverTripState.offline) return;
          state = state.copyWith(errorMessage: message);
        },
      );

      await _wsService.connect();
      final position = _locationService.latestPosition;
      if (position == null) {
        throw const LocationServiceException(
          'Could not read your current location. Check location access and try again.',
        );
      }
      _wsService.sendLocation(
        position.latitude,
        position.longitude,
        position.heading,
      );
      state = state.copyWith(
        status: DriverTripState.onlineIdle,
        isSubmitting: false,
        isDispatchConnected: true,
      );
      ref.read(driverStatusProvider.notifier).setOnline(true);
    } catch (error) {
      _wsService.disconnect();
      _locationService.stopTracking();
      state = state.copyWith(
        status: DriverTripState.offline,
        isSubmitting: false,
        errorMessage: ApiClient.userMessageFor(error),
      );
      ref.read(driverStatusProvider.notifier).setOnline(false);
    }
  }

  void goOffline() {
    _soundService.stopOfferAlert();
    _wsService.disconnect();
    _locationService.stopTracking();

    state = const ActiveTripState(status: DriverTripState.offline);
    ref.read(driverStatusProvider.notifier).setOnline(false);
  }

  /// Inbound trip offer
  void receiveOffer(TripOffer offer) {
    if (state.status != DriverTripState.onlineIdle) return;

    state = state.copyWith(
      status: DriverTripState.offerReceived,
      currentOffer: offer,
      countdownSeconds: offer.countdownSeconds,
    );
    _soundService.startOfferAlert();
  }

  /// Accept Ride within 20s
  Future<void> acceptOffer() async {
    final offer = state.currentOffer;
    if (state.status != DriverTripState.offerReceived ||
        offer == null ||
        state.isSubmitting) {
      return;
    }
    state = state.copyWith(isSubmitting: true, clearErrorMessage: true);
    try {
      final result = await _apiClient.acceptTrip(
        offer.tripId,
        driverId: _wsService.driverId,
      );
      final latestOffer = state.currentOffer ?? offer;
      state = state.copyWith(
        status: DriverTripState.enRouteToPickup,
        currentOffer: latestOffer.copyWith(
          secretCodeWord: result.secretCodeWord ?? latestOffer.secretCodeWord,
        ),
        hasArrived: false,
        isCodeVerified: false,
        isSubmitting: false,
      );
      _soundService.stopOfferAlert();
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: ApiClient.userMessageFor(error),
      );
    }
  }

  /// Decline Ride or Timeout
  void declineOffer() {
    _soundService.stopOfferAlert();
    state = state.copyWith(
      status: DriverTripState.onlineIdle,
      clearCurrentOffer: true,
    );
  }

  /// Driver taps "I HAVE ARRIVED"
  Future<void> markArrived() async {
    final offer = state.currentOffer;
    if (state.status != DriverTripState.enRouteToPickup ||
        offer == null ||
        state.isSubmitting) {
      return;
    }
    state = state.copyWith(isSubmitting: true, clearErrorMessage: true);
    try {
      await _apiClient.markArrived(offer.tripId);
      _soundService.triggerArrivalHaptic();
      state = state.copyWith(
        status: DriverTripState.arrivedVerifying,
        hasArrived: true,
        isSubmitting: false,
      );
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: ApiClient.userMessageFor(error),
      );
    }
  }

  /// Confirm rider's spoken secret code
  void verifySecretCode() {
    _soundService.triggerCodeConfirmedHaptic();
    state = state.copyWith(isCodeVerified: true);
  }

  /// Slide to Start Trip
  Future<void> startTrip() async {
    final offer = state.currentOffer;
    if (state.status != DriverTripState.arrivedVerifying ||
        !state.isCodeVerified ||
        offer == null ||
        state.isSubmitting) {
      return;
    }
    state = state.copyWith(isSubmitting: true, clearErrorMessage: true);
    try {
      await _apiClient.startTrip(offer.tripId);
      state = state.copyWith(
        status: DriverTripState.tripInProgress,
        isSubmitting: false,
      );
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: ApiClient.userMessageFor(error),
      );
    }
  }

  /// Slide to Complete Trip
  Future<void> completeTrip() async {
    final offer = state.currentOffer;
    if (state.status != DriverTripState.tripInProgress ||
        offer == null ||
        state.isSubmitting) {
      return;
    }
    state = state.copyWith(isSubmitting: true, clearErrorMessage: true);
    try {
      final result = await _apiClient.completeTrip(offer.tripId);
      ref
          .read(driverStatusProvider.notifier)
          .incrementRides(result.totalFare ?? offer.fare);
      state = state.copyWith(
        status: DriverTripState.tripCompleted,
        isSubmitting: false,
      );
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: ApiClient.userMessageFor(error),
      );
    }
  }

  /// Cancel trip
  void cancelTrip([String reason = 'The rider canceled the trip.']) {
    _soundService.stopOfferAlert();
    state = state.copyWith(
      status: DriverTripState.tripCanceled,
      cancelReason: reason,
    );
  }

  /// Sets mock state directly for UI testing and visual inspection of drawer sheets.
  void debugSetState(
    DriverTripState status, {
    TripOffer? mockOffer,
    bool hasArrived = false,
    bool isCodeVerified = false,
  }) {
    final offer = mockOffer ??
        const TripOffer(
          tripId: 'mock-trip-101',
          riderName: 'Amina Mensah',
          pickupName: 'Accra Mall, Gate 3 (By Pharmacy)',
          pickupLat: 5.622,
          pickupLng: -0.174,
          destinationName: 'Kotoka International Airport, Terminal 3',
          destLat: 5.605,
          destLng: -0.166,
          distance: '3.4 km',
          durationMinutes: 9,
          fare: 38.00,
          paymentMethod: 'MoMo (Pre-authorized)',
          accessibilityBadge: 'PASSENGER IS BLIND / VISUALLY IMPAIRED',
          landmarkNotes:
              'Passenger is standing under the yellow pharmacy awning wearing dark glasses with white cane.',
          secretCodeWord: 'BLUE MANGO',
          countdownSeconds: 20,
        );

    _soundService.stopOfferAlert();
    state = state.copyWith(
      status: status,
      currentOffer: offer,
      hasArrived: hasArrived,
      isCodeVerified: isCodeVerified,
      countdownSeconds: offer.countdownSeconds,
      cancelReason: status == DriverTripState.tripCanceled
          ? 'Rider changed travel plans.'
          : null,
      clearErrorMessage: true,
      isDispatchConnected: true,
    );
  }

  /// Reset back to Online Idle
  void resetToIdle() {
    state = state.copyWith(
      status: DriverTripState.onlineIdle,
      clearCurrentOffer: true,
      hasArrived: false,
      isCodeVerified: false,
      clearCancelReason: true,
      clearErrorMessage: true,
    );
  }

  @override
  void dispose() {
    _eventSubscription.cancel();
    _connectionErrorSubscription.cancel();
    _dispatchWarningSubscription.cancel();
    _soundService.dispose();
    _wsService.dispose();
    _locationService.stopTracking();
    super.dispose();
  }
}

final activeTripProvider =
    StateNotifierProvider<ActiveTripNotifier, ActiveTripState>(
  (ref) => ActiveTripNotifier(ref),
);
