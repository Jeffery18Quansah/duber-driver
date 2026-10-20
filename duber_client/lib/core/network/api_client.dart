import 'dart:async';

import 'package:dio/dio.dart';
import 'package:duber_client/core/constants/api_endpoints.dart';
import 'package:duber_client/core/services/location_service.dart';
import 'package:duber_client/features/trip/data/trip_action_result.dart';

/// REST client for the documented Duber backend driver trip endpoints.
class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiEndpoints.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 15),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<TripActionResult> acceptTrip(String tripId, {String? driverId}) {
    final resolvedDriverId = driverId?.trim();
    return _postTripAction(
      ApiEndpoints.tripAccept(tripId),
      data: resolvedDriverId == null || resolvedDriverId.isEmpty
          ? const <String, dynamic>{}
          : {'driverId': resolvedDriverId},
    );
  }

  Future<TripActionResult> markArrived(String tripId) {
    return _postTripAction(ApiEndpoints.tripArrived(tripId));
  }

  Future<TripActionResult> startTrip(String tripId) {
    return _postTripAction(ApiEndpoints.tripStart(tripId));
  }

  Future<TripActionResult> completeTrip(String tripId) {
    return _postTripAction(ApiEndpoints.tripComplete(tripId));
  }

  Future<Map<String, dynamic>> getTrip(String tripId) async {
    final response = await _dio.get<Object?>(ApiEndpoints.tripDetails(tripId));
    final body = response.data;
    if (body is Map) return Map<String, dynamic>.from(body);
    throw const FormatException('Backend returned unexpected trip details.');
  }

  Future<TripActionResult> _postTripAction(
    String path, {
    Object? data,
  }) async {
    final response = await _dio.post<Object?>(
      path,
      data: data ?? const <String, dynamic>{},
    );
    final body = response.data;
    if (body == null) return const TripActionResult();
    if (body is Map) {
      final json = Map<String, dynamic>.from(body);
      if (json['success'] == false) {
        throw const FormatException('Backend reported an unsuccessful action.');
      }
      return TripActionResult.fromJson(json);
    }
    throw const FormatException('Backend returned an unexpected response.');
  }

  /// Converts backend/network failures to concise, rider-data-free UI copy.
  static String userMessageFor(Object error) {
    if (error is LocationServiceException) return error.message;
    if (error is TimeoutException) {
      return 'Dispatch did not respond in time. Check your connection and try again.';
    }
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode == null) {
        return 'Could not reach Duber. Check your connection and try again.';
      }

      final message = _backendErrorMessage(error.response?.data);
      if (message != null) return message;
      if (statusCode == 400) {
        return 'Duber rejected that trip action. Refresh the offer and try again.';
      }
      if (statusCode == 404) {
        return 'This trip is no longer available.';
      }
      return 'Duber could not complete that action (HTTP $statusCode). Try again.';
    }

    if (error is FormatException) {
      return 'Duber returned an unexpected response. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}

String? _backendErrorMessage(Object? body) {
  if (body is! Map) return null;
  final error = body['error'];
  if (error is String && error.trim().isNotEmpty) return error.trim();
  if (error is Map) {
    final message = error['message'];
    if (message is String && message.trim().isNotEmpty) return message.trim();
  }
  final message = body['message'];
  if (message is String && message.trim().isNotEmpty) return message.trim();
  return null;
}
