import 'dart:async';
import 'dart:convert';

import 'package:duber_client/core/constants/api_endpoints.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Maintains the driver's dispatch connection and decodes backend events.
class DriverWebSocketService {
  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _channelSub;
  Timer? _reconnectTimer;
  Future<void>? _connectFuture;
  bool _intentionalClose = true;
  bool _reconnectScheduled = false;
  bool _disposed = false;
  String? _driverId;

  final StreamController<Map<String, dynamic>> _eventController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<String> _connectionErrorController =
      StreamController<String>.broadcast();
  final StreamController<String> _dispatchWarningController =
      StreamController<String>.broadcast();

  Stream<Map<String, dynamic>> get events => _eventController.stream;
  Stream<String> get connectionErrors => _connectionErrorController.stream;
  Stream<String> get dispatchWarnings => _dispatchWarningController.stream;
  bool get isConnected => _channelSub != null;
  String? get driverId => _driverId;

  Future<void> connect() {
    if (_disposed) {
      throw StateError('WebSocket service has been disposed.');
    }
    if (isConnected) return Future<void>.value();
    final pending = _connectFuture;
    if (pending != null) return pending;

    _intentionalClose = false;
    _reconnectScheduled = false;
    _reconnectTimer?.cancel();
    final future = _connect();
    _connectFuture = future;
    return future.whenComplete(() {
      if (identical(_connectFuture, future)) {
        _connectFuture = null;
      }
    });
  }

  Future<void> _connect() async {
    final channel = WebSocketChannel.connect(ApiEndpoints.driverWebSocketUri);
    _channel = channel;
    try {
      await channel.ready.timeout(const Duration(seconds: 20));
      if (_intentionalClose || _disposed || !identical(_channel, channel)) {
        await channel.sink.close();
        return;
      }
      _channelSub = channel.stream.listen(
        _handleMessage,
        onError: (Object error, StackTrace stackTrace) =>
            _handleDisconnect(error),
        onDone: _handleDisconnect,
        cancelOnError: true,
      );
    } catch (error) {
      if (identical(_channel, channel)) {
        _channel = null;
      }
      await channel.sink.close();
      _scheduleReconnect(error);
      rethrow;
    }
  }

  void _handleMessage(Object? message) {
    try {
      final String raw;
      if (message is String) {
        raw = message;
      } else if (message is List<int>) {
        raw = utf8.decode(message);
      } else {
        throw const FormatException('Unsupported WebSocket message type.');
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw const FormatException('WebSocket event must be a JSON object.');
      }
      final event = Map<String, dynamic>.from(decoded);
      if (event['event'] == 'connection:ready' && event['data'] is Map) {
        final data = Map<String, dynamic>.from(event['data'] as Map);
        final driverId = data['driverId'];
        if (driverId is String && driverId.isNotEmpty) {
          _driverId = driverId;
        }
      }
      _eventController.add(event);
    } catch (_) {
      _dispatchWarningController.add(
        'Received an invalid dispatch update. Waiting for the next update.',
      );
    }
  }

  void _handleDisconnect([Object? error]) {
    if (_intentionalClose || _disposed) return;
    _channelSub?.cancel();
    _channelSub = null;
    _channel = null;
    _driverId = null;
    _scheduleReconnect(error);
  }

  void _scheduleReconnect(Object? error) {
    if (_intentionalClose || _disposed || _reconnectScheduled) return;
    _reconnectScheduled = true;
    _connectionErrorController.add(
      'Dispatch connection lost. Reconnecting automatically.',
    );
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      _reconnectScheduled = false;
      connect().catchError((Object _) {});
    });
  }

  /// Sends a location update using the backend driver event format.
  void sendLocation(double lat, double lng, double bearing) {
    final channel = _channel;
    if (channel == null || !isConnected || _intentionalClose) return;
    try {
      channel.sink.add(jsonEncode({
        'event': 'driver:location_update',
        'data': {
          'lat': lat,
          'lng': lng,
          'bearing': bearing,
          'timestamp': DateTime.now().toIso8601String(),
        },
      }));
    } catch (error) {
      _handleDisconnect(error);
    }
  }

  void disconnect() {
    _intentionalClose = true;
    _reconnectScheduled = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _channelSub?.cancel();
    _channelSub = null;
    _channel?.sink.close();
    _channel = null;
    _driverId = null;
  }

  void dispose() {
    disconnect();
    _disposed = true;
    _eventController.close();
    _connectionErrorController.close();
    _dispatchWarningController.close();
  }
}
