/// Centralized endpoints for the hosted Duber backend.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'DUBER_API_BASE_URL',
    defaultValue: 'https://duber-backend.onrender.com',
  );
  static const String driverWebSocketPath = '/driver/ws';

  static Uri get driverWebSocketUri {
    final baseUri = Uri.parse(baseUrl);
    return baseUri.replace(
      scheme: baseUri.scheme == 'https' ? 'wss' : 'ws',
      path: driverWebSocketPath,
      query: null,
      fragment: null,
    );
  }

  static String trip(String tripId) => '/trips/${Uri.encodeComponent(tripId)}';
  static String tripDetails(String tripId) => trip(tripId);
  static String tripAccept(String tripId) => '${trip(tripId)}/accept';
  static String tripArrived(String tripId) => '${trip(tripId)}/arrived';
  static String tripStart(String tripId) => '${trip(tripId)}/start';
  static String tripComplete(String tripId) => '${trip(tripId)}/complete';
}
