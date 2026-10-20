# Duber (by Boron Labs)

## Flutter Driver App Implementation Specification

# 1\. Scope & MVP Focus (1-Week Demo)

The Duber Driver App is a focused, single-role mobile application built in Flutter for drivers to receive, accept, navigate, and complete rides booked by visually impaired passengers.  
To guarantee delivery within the 7-day timeline, non-critical features (multi-stop routing, in-app driver wallet management, detailed chat) are excluded. The focus is strictly on reliable real-time dispatch, accessibility awareness banners, and the audio safety handshake.

# 2\. Technical Stack & Dependencies

* Framework: Flutter (Channel stable, Dart 3.x)  
* State Management: flutter\_riverpod (v2.5+)  
* Real-time Transport: web\_socket\_channel (v2.4+)  
* Mapping & Polyline: google\_maps\_flutter (v2.6+), flutter\_polyline\_points  
* Location Services: geolocator (v11.0+)  
* HTTP Client: dio (v5.4+)  
* Audio & Feedback: audioplayers (v6.0+), native HapticFeedback  
* Local Storage: shared\_preferences

## pubspec.yaml

```
name: duber_driver
description: Accessible ride-hailing driver client for Duber.
publish_to: 'none'
version: 1.0.0+1
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.5.1
  web_socket_channel: ^2.4.5
  mapbox_maps_flutter: ^2.31.1
  geolocator: ^11.0.0
  dio: ^5.4.1
  audioplayers: ^6.0.0
  shared_preferences: ^2.2.3
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
```

# 3\. Architecture & Project Structure

The project follows a feature-first Clean Architecture pattern:

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_endpoints.dart
│   │   └── app_colors.dart
│   ├── network/
│   │   ├── api_client.dart
│   │   └── websocket_client.dart
│   └── services/
│       ├── location_service.dart
│       └── sound_service.dart
├── features/
│   ├── auth/
│   │   ├── presentation/login_screen.dart
│   │   └── state/auth_provider.dart
│   ├── home/
│   │   ├── presentation/home_map_screen.dart
│   │   └── state/driver_status_provider.dart
│   ├── dispatch/
│   │   ├── data/trip_offer_model.dart
│   │   ├── presentation/incoming_offer_sheet.dart
│   │   └── state/trip_dispatch_provider.dart
│   └── trip/
│       ├── presentation/en_route_screen.dart
│       ├── presentation/widgets/arrival_handshake_card.dart
│       └── state/active_trip_provider.dart
└── main.dart
```

# 4\. State Management & Real-Time Flow

## Driver App State Machine

```
[ OFFLINE ] ──(Toggle Switch)──> [ ONLINE_IDLE ]
                                        │
                             (trip:offer via WS)
                                        ▼
                             [ OFFER_RECEIVED ]
                                        │ (Accept within 20s)
                                        ▼
                            [ EN_ROUTE_TO_PICKUP ]
                                        │ (Tap "I Have Arrived")
                                        ▼
                            [ ARRIVED_VERIFYING ]
                         (Code Word: "Blue Mango")
                                        │ (Slide to Start)
                                        ▼
                             [ TRIP_IN_PROGRESS ]
                                        │ (Slide to Complete)
                                        ▼
                                 [ ONLINE_IDLE ]
```

## WebSocket Protocol (/driver/ws)

* Outbound (driver:location\_update): Emitted every 4 seconds when driver is online:

```json
{
  "event": "driver:location_update",
  "data": {
    "lat": 5.558231,
    "lng": -0.204510,
    "bearing": 182.4
  }
}
```

* Inbound (trip:offer): Broadcast to the nearest driver:

```json
{
  "event": "trip:offer",
  "data": {
    "tripId": "trip_1029",
    "pickupName": "Ridge Hospital OPD Gate",
    "destinationName": "Accra Mall",
    "pickupLat": 5.560014,
    "pickupLng": -0.205744,
    "destLat": 5.622241,
    "destLng": -0.173322,
    "fare": 35.00,
    "accessibilityBadge": "Blind Passenger",
    "landmarkNotes": "Standing directly at the main entrance gate with a white cane."
  }
}
```

* Inbound (trip:assigned): Locks the ride and displays verification data:

```json
{
  "event": "trip:assigned",
  "data": {
    "tripId": "trip_1029",
    "riderName": "David Mensah",
    "secretCodeWord": "Blue Mango"
  }
}
```

# 5\. Screen Specifications & UI/UX

## Screen 1: Home Map & Status Toggle

* Main Canvas: Full-screen Google Map displaying current vehicle position.  
* Status Pill: Prominently displays OFFLINE (Grey) or ONLINE (Green).  
* Control Toggle: "Go Online / Go Offline" action. Going online immediately opens the WebSocket connection and starts emitting location pings.

## Screen 2: Incoming Ride Offer Modal

* Sound Alert: Plays a looping audible chime and haptic pulse.  
* Accessibility Alert Banner: Bold amber/black banner: ⚠️ PASSENGER IS BLIND / VISUALLY IMPAIRED.  
* Pickup Landmark: Spoken notes clearly rendered (e.g., *"Waiting under the blue canopy by the pharmacy"*).  
* Trip Economics: Fare amount (GHS 35.00) and destination.  
* Countdown Action: Large green ACCEPT RIDE button with a 20-second countdown indicator.

## Screen 3: En-Route & Audio Handshake Screen

* Navigation: Google Maps polyline rendered to the pickup landmark coordinates.  
* Secret Code Word Card: High-contrast box reading: SECRET CODE: \[ BLUE MANGO \].  
* Primary Trigger: Large button: "I HAVE ARRIVED".  
  * Firing this hits POST /trips/:id/arrived, which prompts the backend to push an immediate arrival notice to the rider.  
* Physical Handshake Instructions:  
  * Screen instructs: *"Tap soft horn twice to signal car position"*.  
  * Screen reminds driver to state rider's name aloud and confirm the secret code before starting the trip.  
* Trip Start: Swipe slider \>\>\> SLIDE TO START TRIP \>\>\>.

## Screen 4: In-Trip & Fare Completion

* Map Update: Polyline recalculates to the destination landmark coordinates.  
* Fare Details: Displays total fare to collect (Cash, Mobile Money, or Pre-paid).  
* Completion Action: Swipe slider \>\>\> SLIDE TO COMPLETE TRIP \>\>\>.  
* Reset: Resets state back to ONLINE\_IDLE on completion.

# 6\. Implementation Code Snippets

## 1\. WebSocket Client Service (lib/core/network/websocket\_client.dart)

```dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
class DriverWebSocketService {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _eventController = 
      StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _eventController.stream;
  void connect(String token) {
    final uri = Uri.parse('wss://api.duber.app/driver/ws?token=$token');
    _channel = WebSocketChannel.connect(uri);
    _channel!.stream.listen(
      (data) {
        final parsed = jsonDecode(data as String) as Map<String, dynamic>;
        _eventController.add(parsed);
      },
      onError: (err) => _reconnect(token),
      onDone: () => _reconnect(token),
    );
  }
  void sendLocation(double lat, double lng, double bearing) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode({
        'event': 'driver:location_update',
        'data': {'lat': lat, 'lng': lng, 'bearing': bearing}
      }));
    }
  }
  void _reconnect(String token) {
    Future.delayed(const Duration(seconds: 3), () => connect(token));
  }
  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}
```

## 2\. Location Tracking Service (lib/core/services/location\_service.dart)

```dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';
class DriverLocationService {
  StreamSubscription<Position>? _positionSub;
  Future<void> startTracking(Function(Position) onPosition) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen(onPosition);
  }
  void stopTracking() {
    _positionSub?.cancel();
    _positionSub = null;
  }
}
```

## 3\. Arrival Handshake Widget (lib/features/trip/presentation/widgets/arrival\_handshake\_card.dart)

```dart
import 'package:flutter/material.dart';
class ArrivalHandshakeCard extends StatelessWidget {
  final String secretCodeWord;
  final VoidCallback onMarkArrived;
  final bool hasArrived;
  const ArrivalHandshakeCard({
    super.key,
    required this.secretCodeWord,
    required this.onMarkArrived,
    required this.hasArrived,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade700, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.accessibility_new, color: Colors.black87),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'SECRET CODE: $secretCodeWord',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1.2,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!hasArrived)
            ElevatedButton.icon(
              onPressed: onMarkArrived,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.location_on),
              label: const Text(
                'I HAVE ARRIVED',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            )
          else
            const Row(
              children: [
                Icon(Icons.volume_up, color: Colors.orange, size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sound soft double horn & confirm secret code with rider.',
                    style: TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
```

# 7\. Demo Checklist for Day 7 Run-Through

- [ ] Driver app toggles online/offline cleanly via WebSocket.  
- [ ] Background location emits updates every 4s to backend without crashing.  
- [ ] Incoming ride offer triggers bottom sheet with audible chime and "Blind Passenger" banner.  
- [ ] Tapping "Accept" locks the trip and renders polyline to pickup coordinates on Google Maps.  
- [ ] Secret code word displays prominently in bold.  
- [ ] Tapping "I Have Arrived" fires POST /trips/:id/arrived without delay.

Slide-to-complete transitions back to the idle map seamlessly.