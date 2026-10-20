# Duber - Voice-First Accessible Ride Dispatch System

## Complete Engineering & Architecture Specification (1-Week MVP)

**Author:** Boron Labs  
**Target Platform:** WhatsApp Voice Notes (Rider) + Flutter Mobile App (Driver)  
**Primary Users:** Visually Impaired / Blind Passengers & On-Demand Drivers

---

## 1. System Overview & Core Philosophy

Duber is an on-demand ride dispatch platform engineered specifically for visually impaired riders. Conventional ride-hailing applications depend heavily on visual maps, complex UI menus, and continuous screen interaction. Duber replaces this with an asynchronous voice-note conversation loop on WhatsApp, paired with a specialized Flutter Driver App that enforces clear accessibility indicators and an audio-based safety verification protocol.

### Key Constraints & Design Choices for the 1-Week MVP:

1. **Zero Rider App Installation:** Riders interact via standard WhatsApp Voice Notes. No new mobile app is required for the visually impaired user.
2. **Pre-Mapped Landmark Geolocation:** To resolve the absence of real-time GPS coordinates from standard voice messages, pickup and dropoff points are resolved against curated, high-accuracy landmarks stored in the database.
3. **Decoupled Agent Architecture:** Voice ingestion, Speech-to-Text (STT), conversational dialogue management, and Text-to-Speech (TTS) are handled by an external AI Agent service. The Duber Backend acts as the transactional, spatial, and real-time dispatch core.
4. **Physical Audio Handshake:** To prevent boarding the wrong vehicle on a busy roadside, riders and drivers verify each other using a randomized two-word phonetic secret code (e.g., "Blue Mango") and a double-horn acoustic cue.

---

## 2. End-to-End System Architecture

```mermaid
flowchart TD
    subgraph RiderInterface["Rider Interface"]
        Rider["Blind Passenger"]
        WA["WhatsApp Client"]
    end

    subgraph AgentService["External AI Agent Layer"]
        MetaAPI["Meta WhatsApp Cloud API"]
        STT["STT Engine (Deepgram Nova-2)"]
        LLM["Agent Orchestrator (LLM)"]
        TTS["TTS Engine (Cartesia / ElevenLabs)"]
    end

    subgraph DuberCore["Duber Core Backend"]
        API["Agent REST Gateway"]
        Dispatch["Dispatch Engine"]
        WSServer["WebSocket Server"]
        DB[("PostgreSQL / PostGIS")]
        Cache[("Redis GEO")]
    end

    subgraph DriverInterface["Driver Mobile Client"]
        DriverApp["Flutter Driver App"]
        Driver["Driver"]
    end

    Rider -->|Sends Voice Note| WA
    WA -->|Inbound Webhook| MetaAPI
    MetaAPI -->|Raw Audio| STT
    STT -->|Transcript| LLM

    LLM -->|Resolve Landmark| API
    LLM -->|Quote Fare| API
    LLM -->|Create Trip| API
    API -->|Query Coordinates| DB
    API -->|Trip Details and Codeword| LLM

    LLM -->|Reply Text| TTS
    TTS -->|Audio Note| MetaAPI
    MetaAPI -->|Delivers Audio Note| WA
    WA -->|Plays Back| Rider

    API -->|Queue Ride| Dispatch
    Dispatch -->|Find Nearby Drivers| Cache
    Dispatch -->|Offer Event| WSServer
    WSServer -->|WS Trip Offer| DriverApp
    DriverApp -->|Accept Offer| WSServer
    DriverApp -->|Mark Arrived| API

    API -->|Trip Arrived Webhook| LLM
    DriverApp -->|Horn and Codeword Check| Driver
    Driver <-->|Audio Handshake| Rider
```

---

## 3. Database Schema (PostgreSQL + PostGIS)

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE riders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone_number VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE landmarks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  rider_id UUID REFERENCES riders(id) ON DELETE CASCADE,
  label VARCHAR(120) NOT NULL,
  aliases TEXT[] DEFAULT '{}',
  address TEXT NOT NULL,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  pickup_instructions TEXT NOT NULL,
  location GEOGRAPHY(Point, 4326),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_landmarks_location ON landmarks USING GIST(location);

CREATE TABLE drivers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone_number VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  vehicle_make VARCHAR(50) NOT NULL,
  vehicle_model VARCHAR(50) NOT NULL,
  vehicle_color VARCHAR(30) NOT NULL,
  plate_number VARCHAR(20) NOT NULL,
  is_online BOOLEAN DEFAULT FALSE,
  current_lat DOUBLE PRECISION,
  current_lng DOUBLE PRECISION,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TYPE trip_status AS ENUM (
  'REQUESTED',
  'ACCEPTED',
  'ARRIVED',
  'IN_PROGRESS',
  'COMPLETED',
  'CANCELLED'
);

CREATE TABLE trips (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  rider_id UUID REFERENCES riders(id) NOT NULL,
  driver_id UUID REFERENCES drivers(id),
  pickup_landmark_id UUID REFERENCES landmarks(id) NOT NULL,
  dest_landmark_id UUID REFERENCES landmarks(id) NOT NULL,
  pickup_name VARCHAR(150) NOT NULL,
  pickup_lat DOUBLE PRECISION NOT NULL,
  pickup_lng DOUBLE PRECISION NOT NULL,
  dest_name VARCHAR(150) NOT NULL,
  dest_lat DOUBLE PRECISION NOT NULL,
  dest_lng DOUBLE PRECISION NOT NULL,
  fare NUMERIC(10, 2) NOT NULL,
  secret_code_word VARCHAR(50) NOT NULL,
  status trip_status DEFAULT 'REQUESTED',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_trips_driver_status ON trips(driver_id, status);
```

---

## 4. External Agent Integration REST API

These endpoints are called by the external WhatsApp AI Agent during the conversation pipeline:

### 4.1 Resolve Landmark

Converts informal spoken destination/pickup strings into validated geographic records.

- **Endpoint:** `POST /agent/landmarks/resolve`
- **Request:**
  ```json
  {
    "riderPhone": "+233201234567",
    "query": "Ridge Hospital OPD"
  }
  ```
- **Response (Match Found):**
  ```json
  {
    "matched": true,
    "landmark": {
      "id": "c1f7a0b5-7798-4d64-88aa-3ec1b7dfb01a",
      "name": "Ridge Hospital - OPD Gate",
      "address": "Castle Rd, Accra",
      "latitude": 5.560014,
      "longitude": -0.205744,
      "pickupInstructions": "Waiting under the blue canopy by the pharmacy."
    }
  }
  ```
- **Response (Ambiguous / Not Found):**
  ```json
  {
    "matched": false,
    "suggestions": [
      "Ridge Hospital OPD Gate",
      "Ridge Hospital Emergency Entrance",
      "Ridge Hospital Administration Gate"
    ]
  }
  ```

---

### 4.2 Quote Fare & ETA (Unified 1-Request Resolution & Fare Quotation)

Calculates trip distance, travel duration, and fare. Supports both **direct spoken location strings in 1 request** (which resolves landmarks and quotes in a single round-trip) as well as pre-resolved landmark IDs:

- **Endpoint:** `POST /agent/trips/quote`
- **Request (Unified 1-Request Flow with Spoken Strings):**
  ```json
  {
    "pickup": "Ridge Hospital OPD",
    "destination": "Accra Mall",
    "riderPhone": "+233201234567"
  }
  ```
- **Request (Alternative with Pre-Resolved IDs):**
  ```json
  {
    "pickupLandmarkId": "c1f7a0b5-7798-4d64-88aa-3ec1b7dfb01a",
    "destinationLandmarkId": "a9d3e8e2-2114-4a25-9b88-1fa4b7ee221d"
  }
  ```
- **Response (Resolved & Quoted in 1 Step):**
  ```json
  {
    "matched": true,
    "pickup": {
      "id": "c1f7a0b5-7798-4d64-88aa-3ec1b7dfb01a",
      "name": "Ridge Hospital - OPD Gate",
      "pickupInstructions": "Waiting under the blue canopy right by the outpatient pharmacy entrance."
    },
    "destination": {
      "id": "a9d3e8e2-2114-4a25-9b88-1fa4b7ee221d",
      "name": "Accra Mall - Main Entrance"
    },
    "distanceKm": 9.2,
    "durationMinutes": 25,
    "currency": "GHS",
    "fare": 38.0,
    "speechCopy": "Trip from Ridge Hospital - OPD Gate to Accra Mall - Main Entrance is about 38 Cedis and takes approximately 25 minutes."
  }
  ```

---

### 4.3 Create & Dispatch Trip

Invoked when the rider confirms the ride booking. Generates a secret code word and triggers real-time driver matching.

- **Endpoint:** `POST /agent/trips/create`
- **Request:**
  ```json
  {
    "riderPhone": "+233201234567",
    "riderName": "David Mensah",
    "pickupLandmarkId": "c1f7a0b5-7798-4d64-88aa-3ec1b7dfb01a",
    "destinationLandmarkId": "a9d3e8e2-2114-4a25-9b88-1fa4b7ee221d",
    "fare": 35.0
  }
  ```
- **Response:**
  ```json
  {
    "tripId": "783226db-7928-48b4-92e1-455ef686d081",
    "status": "DISPATCHING",
    "secretCodeWord": "Blue Mango",
    "speechCopy": "Finding a driver near Ridge Hospital OPD. Your secret verification code is Blue Mango."
  }
  ```

---

### 4.4 Outbound Webhooks (Backend to WhatsApp Agent)

When events occur in the Flutter driver app, the backend calls the agent's webhook:

- **Endpoint:** `POST {AGENT_WEBHOOK_URL}/driver-event`

#### Payload 1: Driver Accepts Trip

```json
{
  "event": "trip.accepted",
  "riderPhone": "+233201234567",
  "data": {
    "tripId": "783226db-7928-48b4-92e1-455ef686d081",
    "driverName": "Kwame",
    "vehicle": "Blue Toyota Corolla",
    "plateNumber": "GN 1234-21",
    "etaMinutes": 5,
    "secretCodeWord": "Blue Mango",
    "recommendedSpeech": "Driver Kwame has accepted your ride in a Blue Toyota Corolla, license plate GN 1234. Your secret code word is Blue Mango."
  }
}
```

#### Payload 2: Driver Marks Arrival (Audio Handshake Initiation)

```json
{
  "event": "trip.driver_arrived",
  "riderPhone": "+233201234567",
  "data": {
    "tripId": "783226db-7928-48b4-92e1-455ef686d081",
    "driverName": "Kwame",
    "secretCodeWord": "Blue Mango",
    "recommendedSpeech": "Your driver Kwame has arrived outside. Listen for a double horn tap. Confirm your code word Blue Mango before boarding."
  }
}
```

---

## 5. Driver Dispatch & WebSocket Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor Rider as Visually Impaired Rider
    participant WA as WhatsApp Agent
    participant Core as Duber Backend Core
    participant Redis as Redis GEO
    participant Driver as Flutter Driver App

    Driver->>Core: Connect WS (/driver/ws)
    loop Every 4 seconds
        Driver->>Core: driver:location_update
        Core->>Redis: GEOADD drivers:geo
    end

    Rider->>WA: "Take me from Ridge Hospital OPD to Accra Mall"
    WA->>Core: 1 Request: POST /agent/trips/quote (pickup & dest)
    Core-->>WA: Return Resolved Landmarks & Fare (38 GHS)
    WA-->>Rider: "Trip is 38 Cedis. Say Confirm to book."
    Rider->>WA: "Confirm"
    WA->>Core: POST /agent/trips/create

    Core->>Redis: GEORADIUS 5km ASC
    Redis-->>Core: Matched Driver ID
    Core->>Driver: WS Emit: trip:offer (Accessibility Badge)
    Note over Driver: 20-second countdown chime

    Driver->>Core: POST /trips/:id/accept
    Core->>Driver: WS Emit: trip:assigned (Secret Code: Blue Mango)
    Core->>WA: Webhook: trip.accepted
    WA-->>Rider: "Driver Kwame accepted. Code word is Blue Mango."

    Driver->>Driver: Navigates to Landmark
    Driver->>Core: POST /trips/:id/arrived
    Core->>WA: Webhook: trip.driver_arrived
    WA-->>Rider: "Driver has arrived. Listen for double horn."

    Driver->>Driver: Sounds soft double horn
    Rider->>Driver: "What is your secret code?"
    Driver->>Rider: "Blue Mango"
    Driver->>Core: POST /trips/:id/start
    Driver->>Core: POST /trips/:id/complete
```

---

## 6. Flutter Driver App Implementation

### 6.1 Architecture Overview

The Flutter Driver App is architected using Riverpod 2.x and structured by feature boundaries:

```text
lib/
├── core/
│   ├── network/
│   │   ├── api_client.dart
│   │   └── websocket_client.dart
│   └── services/
│       ├── location_service.dart
│       └── audio_feedback.dart
├── features/
│   ├── home/
│   │   ├── presentation/home_map_screen.dart
│   │   └── state/driver_online_provider.dart
│   ├── dispatch/
│   │   ├── models/trip_offer_model.dart
│   │   ├── presentation/incoming_offer_bottom_sheet.dart
│   │   └── state/dispatch_provider.dart
│   └── trip/
│       ├── presentation/en_route_screen.dart
│       ├── presentation/widgets/arrival_handshake_card.dart
│       └── state/active_trip_provider.dart
└── main.dart
```

---

### 6.2 Key Screen Specifications & UI States

#### Screen 1: Home Map & Online Toggle

- **Full-screen Google Map:** Dynamically tracks vehicle coordinates.
- **Status Pill:** Prominently displays `OFFLINE` (Grey) or `ONLINE` (Green).
- **Toggle Action:** Switching to online starts location emission (`driver:location_update` every 4s) and joins the Redis dispatch pool.

#### Screen 2: Incoming Offer Modal (`trip:offer`)

- **Chime & Haptic Pulse:** Continuous auditory alerting until user acts.
- **Accessibility Badge:** High-contrast banner: `PASSENGER IS BLIND / VISUALLY IMPAIRED`.
- **Landmark Guidance:** Boldly prints physical location details: _"Waiting under the blue canopy by the pharmacy."_
- **Action:** Large 20-second countdown button: `ACCEPT RIDE`.

#### Screen 3: En-Route & Audio Safety Handshake

- **Polyline Map Routing:** Route rendered to pickup coordinates.
- **Secret Code Card:** High-visibility persistent container: `VERIFICATION CODE: [ BLUE MANGO ]`.
- **I HAVE ARRIVED Action:** Firing this updates backend status and immediately triggers the automated rider voice notification.
- **Acoustic Indicator Instructions:** App displays prompt: _"Sound soft double horn & verify secret code with rider."_
- **Trip Progression:** Slide to start trip (enabled post-arrival).

#### Screen 4: In-Trip & Fare Completion

- **Navigation:** Route updates to destination landmark.
- **Fare Collection Card:** Displays total fare to collect (`GHS 35.00`).
- **Completion Action:** Slide to complete trip. Transitions driver back to `ONLINE_IDLE`.

---

### 6.3 Complete Production-Ready Flutter Widgets

#### 1. Resilient WebSocket Client Service

```dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class DriverWebSocketClient {
  final Uri serverUri;
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _incomingEvents =
      StreamController<Map<String, dynamic>>.broadcast();

  bool _isDisposed = false;
  Timer? _reconnectTimer;

  DriverWebSocketClient({required this.serverUri});

  Stream<Map<String, dynamic>> get stream => _incomingEvents.stream;

  void connect(String jwtToken) {
    _isDisposed = false;
    final uriWithAuth = serverUri.replace(
      queryParameters: {'token': jwtToken},
    );

    try {
      _channel = WebSocketChannel.connect(uriWithAuth);
      _channel!.stream.listen(
        (rawData) {
          final decoded = jsonDecode(rawData as String) as Map<String, dynamic>;
          _incomingEvents.add(decoded);
        },
        onError: (err) => _scheduleReconnect(jwtToken),
        onDone: () => _scheduleReconnect(jwtToken),
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect(jwtToken);
    }
  }

  void sendLocationUpdate(double lat, double lng, double bearing) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode({
        'event': 'driver:location_update',
        'data': {
          'lat': lat,
          'lng': lng,
          'bearing': bearing,
          'timestamp': DateTime.now().toIso8601String(),
        }
      }));
    }
  }

  void _scheduleReconnect(String token) {
    if (_isDisposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () => connect(token));
  }

  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _incomingEvents.close();
  }
}
```

#### 2. Arrival Verification & Handshake UI Widget

```dart
import 'package:flutter/material.dart';

class ArrivalHandshakeCard extends StatelessWidget {
  final String secretCodeWord;
  final String landmarkPickupNotes;
  final bool hasArrived;
  final VoidCallback onMarkArrived;

  const ArrivalHandshakeCard({
    super.key,
    required this.secretCodeWord,
    required this.landmarkPickupNotes,
    required this.hasArrived,
    required this.onMarkArrived,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFEEBA), width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.accessibility_new, color: Color(0xFF856404)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PASSENGER IS BLIND / LOW VISION',
                        style: TextStyle(
                          color: Color(0xFF856404),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        landmarkPickupNotes,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.indigo.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'SECRET CODE WORD:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  secretCodeWord.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 1.2,
                    color: Colors.indigo.shade900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!hasArrived)
            ElevatedButton.icon(
              onPressed: onMarkArrived,
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              label: const Text(
                'I HAVE ARRIVED AT LANDMARK',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: const Row(
                children: [
                  Icon(Icons.volume_up, color: Colors.green, size: 28),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Rider notified. Tap horn twice gently and confirm secret code before boarding.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
```

---

## 7. 7-Day Demo Sprint Checklist

| Day       | Primary Deliverables                                                                                          | Milestone Verification                                                                                |
| :-------- | :------------------------------------------------------------------------------------------------------------ | :---------------------------------------------------------------------------------------------------- |
| **Day 1** | PostgreSQL & PostGIS migrations; Seed 15 core city landmarks; Redis GEO setup.                                | Query landmarks via PostGIS spatial distance; confirm Redis GEOADD and GEORADIUS work in CLI.         |
| **Day 2** | Fastify REST endpoints (`/agent/landmarks/resolve`, `/agent/trips/quote`, `/agent/trips/create`).             | Test mock API calls using curl; verify fare calculation and codeword assignment.                      |
| **Day 3** | WebSocket server gateway (`/driver/ws`); In-memory driver connection pool; Dispatch engine.                   | Send mock location updates; trigger `trip:offer` over WebSocket to test client.                       |
| **Day 4** | Flutter Driver App base: Google Maps integration, Riverpod state architecture, and online/offline toggle.     | App boots, tracks location via geolocator, and updates Redis coordinates continuously.                |
| **Day 5** | Flutter Driver Dispatch UI: Incoming offer BottomSheet, Blind Passenger badge, Arrival trigger.               | Full driver UI lifecycle: Offer incoming -> Accept -> Arrived -> Complete.                            |
| **Day 6** | End-to-End Integration: Connect External WhatsApp Voice Agent to Backend Core APIs.                           | Send voice note on WhatsApp -> Phone rings Flutter driver app -> Driver accepts -> WhatsApp confirms. |
| **Day 7** | Latency optimization, double-horn acoustic cue testing, network disconnect rehearsals, and live demo dry run. | Flawless 3-minute live pitch demonstration without manual interventions.                              |
