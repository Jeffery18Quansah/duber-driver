import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationServiceException implements Exception {
  const LocationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Tracks the driver's foreground location and sends four-second updates.
class DriverLocationService {
  StreamSubscription<Position>? _positionSub;
  Timer? _periodicPingTimer;
  Position? _latestPosition;

  Position? get latestPosition => _latestPosition;

  Future<void> startTracking({
    required Function(Position) onPosition,
    required Function(double lat, double lng, double bearing) onPing,
    Function(String message)? onError,
  }) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        'Turn on location services before going online.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        'Allow Duber Driver to access location before going online.',
      );
    }

    try {
      _latestPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } on TimeoutException {
      throw const LocationServiceException(
        'Could not get a GPS fix within 10 seconds. Allow location access and '
        'make sure the device can determine its position before going online.',
      );
    }
    onPosition(_latestPosition!);
    onPing(
      _latestPosition!.latitude,
      _latestPosition!.longitude,
      _latestPosition!.heading,
    );

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
    await _positionSub?.cancel();
    _positionSub =
        Geolocator.getPositionStream(locationSettings: settings).listen(
      (position) {
        _latestPosition = position;
        onPosition(position);
      },
      onError: (Object _) {
        onError?.call(
          'Live location updates stopped. Check location permissions.',
        );
      },
    );

    _periodicPingTimer?.cancel();
    _periodicPingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final position = _latestPosition;
      if (position != null) {
        onPing(position.latitude, position.longitude, position.heading);
      }
    });
  }

  void stopTracking() {
    _positionSub?.cancel();
    _positionSub = null;
    _periodicPingTimer?.cancel();
    _periodicPingTimer = null;
    _latestPosition = null;
  }
}
