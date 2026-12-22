# Loof production architecture

This document records the approved production stack for Loof.

## Approved stack

- Flutter (Android client; keep iOS build possible later).
- Firebase Authentication for phone-based rider/driver sign-in.
- Cloud Firestore for user profiles, driver availability, ride requests, ride state, and ratings.
- Firebase Cloud Messaging for ride and account notifications.
- Cloud Functions for trusted server-side ride matching, fare calculation, state transitions, and notification dispatch.
- MapLibre for map rendering with OpenStreetMap-compatible tile providers.
- OpenStreetMap data for geographic context. Select a production tile provider and comply with its attribution, caching, and usage policy; do not rely on the public demo tile server for production.
- A routing/geocoding provider behind a small service abstraction. Evaluate OSRM/Valhalla for routing and Nominatim-compatible geocoding; do not treat public community demo endpoints as guaranteed production infrastructure.
- Geolocator (or equivalent maintained Flutter location plugin) for foreground location with explicit runtime permission handling.

## Required Firebase setup

Create a Firebase project owned by the Loof operator, register the Android application using the final application ID, and enable:
1. Phone Authentication (including test numbers for development).
2. Cloud Firestore in a region selected for the intended operating market and applicable data rules.
3. Firebase Cloud Messaging.
4. Cloud Functions with billing and deployment permissions configured.

Generate platform configuration with FlutterFire CLI. Do not commit service-account private keys, admin credentials, signing keys, or production secrets. Keep privileged operations in Cloud Functions. Restrict Firestore access with authenticated, role-aware Security Rules and validate every ride state transition server-side.

## Core data model (initial)

- users/{uid}: role, displayName, phoneNumber, createdAt, accountStatus.
- drivers/{uid}: approvalStatus, availability, vehicle, lastLocation, updatedAt.
- rides/{rideId}: riderId, driverId, pickup, destination, status, fareEstimate, fareFinal, timestamps.
- rides/{rideId}/events/{eventId}: actorId, eventType, createdAt, safe metadata.
- ratings/{ratingId}: rideId, fromUid, toUid, score, createdAt.

Never expose a driver's precise live location to unrelated users. Share it only with the assigned rider during an active trip, subject to security rules and retention policy.

## Delivery phases

1. Foundation: Firebase project, FlutterFire configuration, localization (Arabic/English/Kurdish), permissions, and environment separation.
2. Maps: real device location, place search/geocoding, route preview, navigation state, attribution, and provider limits.
3. Ride lifecycle: rider/driver roles, driver onboarding and approval, ride request, server-side matching, accept/reject, arrival, start, completion, cancellation.
4. Live operations: FCM notifications, assigned-trip location updates, fare calculation, history, ratings, support, and admin tools.
5. Release readiness: Firestore rules tests, function tests, Android permission review, privacy policy, crash reporting, signing, and staged field testing.

## Important product status

The current repository is an MVP UI, not a live ride-hailing service. Do not advertise live dispatch, traffic, turn-by-turn guidance, or real driver tracking until the corresponding provider integrations and end-to-end tests are complete.
