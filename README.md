# VybeCabs Rider App

Flutter rider app — login → book → track → history — built with real Firebase
Authentication and Google Maps.

## Architecture

- **State management:** `flutter_bloc`, applied consistently across the app:
  - `AuthBloc` — Firebase auth status (unknown / loading / authenticated / unauthenticated / error).
  - `RideBloc` — a single state machine (`RideStatus` enum) that drives Home, Finding
    Driver, Live Tracking and Trip Completed. One BLoC instead of three because it's one
    continuous ride, not three unrelated features — screens just react to `status`.
- **Navigation:** `go_router`, with a `redirect` driven by `AuthBloc`'s stream so
  login/logout automatically routes to the right screen (`core/router/app_router.dart`).
- **Structure:** feature-first (`features/auth`, `features/home`, `features/booking`,
  `features/tracking`, `features/history`), each with its own `bloc/`, `data/`,
  `presentation/`. `core/` holds theme, router, shared models, and `dummy_data.dart`.
- **Dummy data seam:** every screen reads from `core/constants/dummy_data.dart` (drop
  locations, driver info, ride history, simulated car paths). Swapping in a real backend
  later means replacing that one file with repository calls — no BLoC or UI changes needed.

## Auth method: Email/Password

Used Firebase email/password instead of phone OTP. Reasoning: phone OTP needs SHA-1
fingerprints registered in the Firebase console, the Play Integrity API, and (on iOS) APNs
config — all environment-specific setup that doesn't demo well on someone else's machine.
Email/password is still real Firebase Auth (not mocked) — same loading/error/session-
persistence behavior, visible in the Firebase Console's Users tab.
`AuthRepository.signInOrRegister` auto-creates the account on first login, so there's no
separate sign-up screen to build.

## Live location

`HomeScreen` uses `Geolocator.getPositionStream()` (not a one-shot `getCurrentPosition()`)
so the map keeps following the device as it actually moves, with a 5m `distanceFilter` to
avoid over-firing. Handles the full permission lifecycle: `denied` → re-prompt,
`deniedForever` → an in-app banner linking to `Geolocator.openAppSettings()`, and
location-services-off as a silent fallback so the map never just breaks.

The current-location pin is drawn as an explicit `Marker` from `RideState.currentLocation`,
rather than relying solely on `myLocationEnabled`'s native blue dot — that native indicator
has known rendering gaps on some emulators/devices even with permissions fully granted, so
this guarantees the pin shows regardless.

## Ride simulation

`RideBloc` uses a `Timer.periodic` (1.2s tick) to walk through a hardcoded list of
`LatLng` points from `dummy_data.dart`, emitting a new `carPosition` each tick — this
stands in for real driver GPS. When the last point is reached, the bloc auto-transitions
the status (`enRouteToPickup` → `driverArrived`, then after "Start Trip",
`tripInProgress` → `tripCompleted`).

## Setup

```bash
flutter create . --platforms=android,ios   # generates android/ and ios/ folders
flutter pub get

dart pub global activate flutterfire_cli
flutterfire configure
```

Enable **Email/Password** under Firebase Console → Authentication → Sign-in method.

Google Maps needs an API key with "Maps SDK for Android" (+ iOS if building iOS) enabled,
added to `android/app/src/main/AndroidManifest.xml` as a `com.google.android.geo.API_KEY`
meta-data entry, along with location permissions. I developed and tested this project
using my own Google Maps API key.

## Screens

| Screen | Route | What it does |
|---|---|---|
| Splash | `/splash` | Checks Firebase auth state, routes accordingly |
| Login | `/login` | Email/password sign-in with validation, loading, error snackbar |
| Home | `/home` | Live-updating Google Map, "Where to?" sheet, dummy fare/ETA, Book Ride |
| Finding Driver | `/finding-driver` | 3.5s searching animation → dummy driver assigned |
| Live Tracking | `/tracking` | Animated car marker along a fake path, driver card, arrived → start trip → drop |
| Trip Completed | `/trip-completed` | Fare summary, back to home (resets ride state) |
| Ride History | `/history` | 6 hardcoded past rides |

## Known gaps / what I'd do with more time

- Reverse-geocode the current location into a readable pickup address (currently shows
  raw lat/lng as a map marker only).
- Persist ride history to `shared_preferences` so a completed ride actually appends to
  the list instead of the list being fully static.
- Unit tests for `RideBloc` and `AuthBloc` state transitions.
