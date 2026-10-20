import 'package:duber_client/features/dispatch/data/trip_offer_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TripOffer.fromJson', () {
    test('parses coordinates nested in pickup and destination objects', () {
      final offer = TripOffer.fromJson({
        'trip': {
          'id': 'trip-123',
          'pickup': {
            'name': 'Ridge Hospital',
            'latitude': 5.56,
            'longitude': -0.20,
          },
          'destination': {
            'name': 'Accra Mall',
            'latitude': 5.62,
            'longitude': -0.17,
          },
          'fare': 38,
        },
      });

      expect(offer.tripId, 'trip-123');
      expect(offer.pickupName, 'Ridge Hospital');
      expect(offer.destinationName, 'Accra Mall');
      expect(offer.pickupLat, 5.56);
      expect(offer.destLng, -0.17);
      expect(offer.fare, 38);
    });

    test('parses live backend WebSocket trip:offer payload with string fare', () {
      final offer = TripOffer.fromJson({
        'tripId': 'd112d360-209f-4fed-b3d5-c13172ce3fca',
        'pickupName': 'Ridge Hospital - OPD Gate',
        'pickupLat': 5.560014,
        'pickupLng': -0.205744,
        'destName': 'Accra Mall - Main Entrance',
        'destLat': 5.622222,
        'destLng': -0.174444,
        'fare': '38.00',
        'isPassengerBlind': true,
        'accessibilityNotice': 'PASSENGER IS BLIND / VISUALLY IMPAIRED',
        'landmarkPickupNotes':
            'Waiting under the blue canopy right by the outpatient pharmacy entrance.',
        'countdownSeconds': 20,
      });

      expect(offer.tripId, 'd112d360-209f-4fed-b3d5-c13172ce3fca');
      expect(offer.pickupName, 'Ridge Hospital - OPD Gate');
      expect(offer.destinationName, 'Accra Mall - Main Entrance');
      expect(offer.pickupLat, 5.560014);
      expect(offer.pickupLng, -0.205744);
      expect(offer.destLat, 5.622222);
      expect(offer.destLng, -0.174444);
      expect(offer.fare, 38.0);
      expect(offer.accessibilityBadge, 'PASSENGER IS BLIND / VISUALLY IMPAIRED');
      expect(
        offer.landmarkNotes,
        'Waiting under the blue canopy right by the outpatient pharmacy entrance.',
      );
      expect(offer.countdownSeconds, 20);
    });
  });
}
