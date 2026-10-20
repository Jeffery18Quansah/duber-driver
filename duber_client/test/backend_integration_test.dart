import 'package:duber_client/core/constants/api_endpoints.dart';
import 'package:duber_client/core/network/api_client.dart';
import 'package:duber_client/features/dispatch/data/trip_offer_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';

void main() {
  group('Hosted backend contract', () {
    test('uses hosted API and matching secure WebSocket endpoint', () {
      expect(
        ApiEndpoints.baseUrl,
        'https://duber-backend.onrender.com',
      );
      expect(
        ApiEndpoints.driverWebSocketUri,
        Uri.parse('wss://duber-backend.onrender.com/driver/ws'),
      );
    });

    test('parses the backend trip database field names', () {
      final offer = TripOffer.fromJson({
        'id': '783226db-7928-48b4-92e1-455ef686d081',
        'pickup_name': 'Ridge Hospital - OPD Gate',
        'pickup_lat': 5.560014,
        'pickup_lng': -0.205744,
        'dest_name': 'Accra Mall - Main Entrance',
        'dest_lat': 5.622289,
        'dest_lng': -0.174241,
        'fare': 38,
        'secret_code_word': 'Golden Mango',
      });

      expect(offer.tripId, '783226db-7928-48b4-92e1-455ef686d081');
      expect(offer.pickupName, 'Ridge Hospital - OPD Gate');
      expect(offer.destinationName, 'Accra Mall - Main Entrance');
      expect(offer.pickupLat, 5.560014);
      expect(offer.destLng, -0.174241);
      expect(offer.fare, 38);
      expect(offer.secretCodeWord, 'Golden Mango');
    });

    test('rejects incomplete offers rather than fabricating trip data', () {
      expect(
        () => TripOffer.fromJson({'id': 'trip-id'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('accepts a ride through the documented trip route', () async {
      RequestOptions? request;
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              request = options;
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'success': true,
                    'status': 'ACCEPTED',
                    'secretCodeWord': 'Golden Mango',
                  },
                ),
              );
            },
          ),
        );

      const driverId = '7b13a7c6-2c5e-4c74-9b16-563b78298711';
      final result =
          await ApiClient(dio: dio).acceptTrip('trip-id', driverId: driverId);

      expect(request?.method, 'POST');
      expect(request?.path, '/trips/trip-id/accept');
      expect(request?.data, {'driverId': driverId});
      expect(result.status, 'ACCEPTED');
      expect(result.secretCodeWord, 'Golden Mango');
    });

    test('loads full trip details when a dispatch offer only has its ID',
        () async {
      RequestOptions? request;
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              request = options;
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'id': 'trip-id',
                    'pickup_name': 'Ridge Hospital - OPD Gate',
                    'pickup_lat': 5.560014,
                    'pickup_lng': -0.205744,
                    'dest_name': 'Accra Mall - Main Entrance',
                    'dest_lat': 5.622222,
                    'dest_lng': -0.174444,
                    'fare': 38,
                  },
                ),
              );
            },
          ),
        );

      final details = await ApiClient(dio: dio).getTrip('trip-id');
      final offer = TripOffer.fromJson(details);

      expect(request?.method, 'GET');
      expect(request?.path, '/trips/trip-id');
      expect(offer.tripId, 'trip-id');
      expect(offer.pickupName, 'Ridge Hospital - OPD Gate');
    });

    test('posts arrival, start, and completion to documented endpoints',
        () async {
      final requests = <String>[];
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add('${options.method} ${options.path}');
              expect(options.data, isA<Map>());
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {'success': true},
                ),
              );
            },
          ),
        );
      final api = ApiClient(dio: dio);

      await api.markArrived('trip-id');
      await api.startTrip('trip-id');
      await api.completeTrip('trip-id');

      expect(requests, [
        'POST /trips/trip-id/arrived',
        'POST /trips/trip-id/start',
        'POST /trips/trip-id/complete',
      ]);
    });
  });
}
