/// Typed model for incoming ride offers and assigned trip details.
///
/// Follows AGENTS.md and Duber product spec.
class TripOffer {
  const TripOffer({
    required this.tripId,
    required this.pickupName,
    required this.destinationName,
    required this.pickupLat,
    required this.pickupLng,
    required this.destLat,
    required this.destLng,
    required this.fare,
    this.accessibilityBadge = 'PASSENGER IS BLIND / VISUALLY IMPAIRED',
    this.landmarkNotes =
        'Standing directly at the main entrance gate with a white cane.',
    this.distance = '2.4 km',
    this.durationMinutes = 7,
    this.countdownSeconds = 20,
    this.riderName = 'David Mensah',
    this.secretCodeWord = 'Blue Mango',
    this.paymentMethod = 'Cash / Mobile Money',
  });

  final String tripId;
  final String pickupName;
  final String destinationName;
  final double pickupLat;
  final double pickupLng;
  final double destLat;
  final double destLng;
  final double fare;
  final String accessibilityBadge;
  final String landmarkNotes;
  final String distance;
  final int durationMinutes;
  final int countdownSeconds;
  final String riderName;
  final String secretCodeWord;
  final String paymentMethod;

  factory TripOffer.fromJson(Map<String, dynamic> json) {
    final trip = _asJsonMap(json['trip']) ?? _asJsonMap(json['offer']) ?? json;
    final pickup = _asJsonMap(trip['pickup']) ?? const <String, dynamic>{};
    final destination =
        _asJsonMap(trip['destination']) ?? const <String, dynamic>{};
    final distanceKm = _readNumber(trip, const ['distanceKm', 'distance_km']);
    final duration =
        _readNumber(trip, const ['durationMinutes', 'duration_minutes']);
    final countdown =
        _readNumber(trip, const ['countdownSeconds', 'countdown_seconds']);

    return TripOffer(
      tripId: _requiredString(trip, const ['tripId', 'trip_id', 'id']),
      pickupName: _requiredString(
        trip,
        const ['pickupName', 'pickup_name'],
        nested: pickup,
        nestedKeys: const ['name', 'label'],
      ),
      destinationName: _requiredString(
        trip,
        const ['destinationName', 'destination_name', 'destName', 'dest_name'],
        nested: destination,
        nestedKeys: const ['name', 'label'],
      ),
      pickupLat: _requiredNumber(
        trip,
        const ['pickupLat', 'pickup_lat'],
        nested: pickup,
        nestedKeys: const ['latitude', 'lat'],
      ),
      pickupLng: _requiredNumber(
        trip,
        const ['pickupLng', 'pickup_lng'],
        nested: pickup,
        nestedKeys: const ['longitude', 'lng', 'lon'],
      ),
      destLat: _requiredNumber(
        trip,
        const ['destLat', 'dest_lat', 'destinationLat', 'destination_lat'],
        nested: destination,
        nestedKeys: const ['latitude', 'lat'],
      ),
      destLng: _requiredNumber(
        trip,
        const ['destLng', 'dest_lng', 'destinationLng', 'destination_lng'],
        nested: destination,
        nestedKeys: const ['longitude', 'lng', 'lon'],
      ),
      fare: _requiredNumber(trip, const ['fare']),
      accessibilityBadge: _optionalString(
        trip,
        const [
          'accessibilityNotice',
          'accessibility_notice',
          'accessibilityBadge',
          'accessibility_badge'
        ],
        fallback: 'PASSENGER IS BLIND / VISUALLY IMPAIRED',
      ),
      landmarkNotes: _optionalString(
        trip,
        const [
          'landmarkPickupNotes',
          'landmark_pickup_notes',
          'landmarkNotes',
          'landmark_notes',
          'pickupInstructions',
          'pickup_instructions'
        ],
        nested: pickup,
        nestedKeys: const ['pickupInstructions', 'pickup_instructions'],
        fallback: 'Follow the pickup landmark instructions.',
      ),
      distance: _optionalString(
        trip,
        const ['distance'],
        fallback:
            distanceKm == null ? '—' : '${distanceKm.toStringAsFixed(1)} km',
      ),
      durationMinutes: duration?.round() ?? 0,
      countdownSeconds: countdown?.round() ?? 20,
      riderName: _optionalString(
        trip,
        const ['riderName', 'rider_name'],
        fallback: '',
      ),
      secretCodeWord: _optionalString(
        trip,
        const ['secretCodeWord', 'secret_code_word'],
        fallback: '',
      ),
      paymentMethod: _optionalString(
        trip,
        const ['paymentMethod', 'payment_method'],
        fallback: 'Cash / Mobile Money',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tripId': tripId,
      'pickupName': pickupName,
      'destinationName': destinationName,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'destLat': destLat,
      'destLng': destLng,
      'fare': fare,
      'accessibilityBadge': accessibilityBadge,
      'landmarkNotes': landmarkNotes,
      'distance': distance,
      'durationMinutes': durationMinutes,
      'countdownSeconds': countdownSeconds,
      'riderName': riderName,
      'secretCodeWord': secretCodeWord,
      'paymentMethod': paymentMethod,
    };
  }

  static Map<String, dynamic>? _asJsonMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static Object? _readValue(
    Map<String, dynamic> json,
    List<String> keys, {
    Map<String, dynamic>? nested,
    List<String> nestedKeys = const [],
  }) {
    for (final key in keys) {
      if (json[key] != null) return json[key];
    }
    if (nested != null) {
      for (final key in nestedKeys) {
        if (nested[key] != null) return nested[key];
      }
    }
    return null;
  }

  static String _requiredString(
    Map<String, dynamic> json,
    List<String> keys, {
    Map<String, dynamic>? nested,
    List<String> nestedKeys = const [],
  }) {
    final value = _readValue(
      json,
      keys,
      nested: nested,
      nestedKeys: nestedKeys,
    );
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw FormatException('Trip offer is missing ${keys.first}.');
  }

  static double _requiredNumber(
    Map<String, dynamic> json,
    List<String> keys, {
    Map<String, dynamic>? nested,
    List<String> nestedKeys = const [],
  }) {
    final value = _readValue(
      json,
      keys,
      nested: nested,
      nestedKeys: nestedKeys,
    );
    if (value is num && value.isFinite) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null && parsed.isFinite) return parsed;
    }
    throw FormatException('Trip offer is missing ${keys.first}.');
  }

  static double? _readNumber(Map<String, dynamic> json, List<String> keys) {
    final value = _readValue(json, keys);
    if (value is num && value.isFinite) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null && parsed.isFinite) return parsed;
    }
    return null;
  }

  static String _optionalString(
    Map<String, dynamic> json,
    List<String> keys, {
    Map<String, dynamic>? nested,
    List<String> nestedKeys = const [],
    required String fallback,
  }) {
    final value = _readValue(
      json,
      keys,
      nested: nested,
      nestedKeys: nestedKeys,
    );
    return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
  }

  TripOffer copyWith({
    String? tripId,
    String? pickupName,
    String? destinationName,
    double? pickupLat,
    double? pickupLng,
    double? destLat,
    double? destLng,
    double? fare,
    String? accessibilityBadge,
    String? landmarkNotes,
    String? distance,
    int? durationMinutes,
    int? countdownSeconds,
    String? riderName,
    String? secretCodeWord,
    String? paymentMethod,
  }) {
    return TripOffer(
      tripId: tripId ?? this.tripId,
      pickupName: pickupName ?? this.pickupName,
      destinationName: destinationName ?? this.destinationName,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      destLat: destLat ?? this.destLat,
      destLng: destLng ?? this.destLng,
      fare: fare ?? this.fare,
      accessibilityBadge: accessibilityBadge ?? this.accessibilityBadge,
      landmarkNotes: landmarkNotes ?? this.landmarkNotes,
      distance: distance ?? this.distance,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      riderName: riderName ?? this.riderName,
      secretCodeWord: secretCodeWord ?? this.secretCodeWord,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}
