# Duber Driver App

Flutter driver application for Duber.

## Backend integration

The app targets the hosted API at `https://duber-backend.onrender.com` by
default. Driver dispatch uses the `/driver/ws` WebSocket; trip actions use the
documented `POST /trips/{id}/accept`, `/arrived`, `/start`, and `/complete`
routes. API base URL can be overridden at build/run time:

```powershell
flutter run --dart-define="DUBER_API_BASE_URL=https://your-api-host"
```

No authentication is used. The dispatch WebSocket sends a `connection:ready`
event with the driver's session ID; the client uses that ID when accepting an
offer. The hosted OpenAPI contract does not describe WebSocket messages, so the
offer and assignment parsers follow the event examples in
`web/implementation.md`.

### Run an end-to-end dispatch demo

1. Start the app with a Mapbox token and allow location access:

   ```powershell
   flutter run -d chrome `
     --dart-define="MAPBOX_ACCESS_TOKEN=<your-mapbox-public-token>" `
     --dart-define="DUBER_API_BASE_URL=https://duber-backend.onrender.com"
   ```

   On Chrome, use DevTools **More tools → Sensors** to set a location near the
   pickup landmark (the dispatcher matches drivers within its configured
   radius). Keep the tab open and grant location permission. The app now gets a
   real GPS fix before it reports Online or opens dispatch.

2. In a separate PowerShell window, optionally preview the fare and landmark
   resolution:

   ```powershell
   $base = 'https://duber-backend.onrender.com'
   $quoteBody = @{
     pickup = 'Ridge Hospital OPD'
     destination = 'Accra Mall'
     riderPhone = '+233200000000'
   } | ConvertTo-Json

   Invoke-RestMethod -Method Post -Uri "$base/agent/trips/quote" `
     -ContentType 'application/json' -Body $quoteBody
   ```

3. Create a trip to trigger a real dispatch offer to online nearby drivers:

   ```powershell
   $tripBody = @{
     riderPhone = '+233200000000'
     riderName = 'Demo Rider'
     pickupLandmarkId = 'c1f7a0b5-7798-4d64-88aa-3ec1b7dfb01a'
     destinationLandmarkId = 'a9d3e8e2-2114-4a25-9b88-1fa4b7ee221d'
     fare = 38
   } | ConvertTo-Json

   $trip = Invoke-RestMethod -Method Post -Uri "$base/agent/trips/create" `
     -ContentType 'application/json' -Body $tripBody
   $trip | Format-List
   ```

   Landmark IDs can be refreshed with `Invoke-RestMethod "$base/landmarks"`.
   Creating a trip writes a real backend record and may dispatch it; this is
   not a mock offer.

4. Complete the ride in the driver app. **Accept Ride** calls
   `POST /trips/{id}/accept`; **I Have Arrived** calls
   `POST /trips/{id}/arrived`; verifying the rider's spoken code enables
   **Start Trip**, which calls `POST /trips/{id}/start`; completing the ride
   calls `POST /trips/{id}/complete`.

For API-only testing, the same routes can be called from Swagger at
`https://duber-backend.onrender.com/docs`. Use the `tripId` returned by trip
creation. Avoid creating duplicate trip records for a demo; each create call
may dispatch another real offer.

If an offer does not appear, check the created trip using
`GET /trips/{tripId}` in Swagger. The response includes its dispatch `status`
and `driver_id`; a missing driver assignment means the backend did not assign
it to a connected driver. Confirm the driver is Online and that the browser's
simulated GPS location is within the backend's dispatch radius of pickup.
When the server emits an offer with only a trip ID, the app now fetches the
full trip record before displaying it.

## Mapbox setup

The app uses `mapbox_maps_flutter` for the driver map. The Mapbox public access
token is intentionally not committed to source control. Provide it at runtime
with Dart's compile-time environment flag:

```powershell
flutter run --dart-define=MAPBOX_ACCESS_TOKEN=<your-mapbox-public-token>
```

For a release build, pass the same flag to the relevant `flutter build`
command. Restrict the token in the Mapbox dashboard to the app's required
scopes and rotate any token that has been exposed outside the intended team.

The map supports native pan, pinch-to-zoom, rotation, pickup/destination
markers, driver location updates, and recentering. Route rendering currently
uses the trip coordinates as an overlay; integrating turn-by-turn routing
requires a confirmed Directions API contract.

Provide both the map token and API settings in the same run command when
needed:

```powershell
flutter run -d chrome `
  --dart-define="MAPBOX_ACCESS_TOKEN=<your-mapbox-public-token>" `
  --dart-define="DUBER_API_BASE_URL=https://duber-backend.onrender.com"
```
