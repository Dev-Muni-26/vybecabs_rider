# VybeCabs Rider App

Flutter Developer Assignment — full rider flow (login → book → track → history) built on
dummy data, with real Firebase Authentication.

## Architecture

- **State management:** `flutter_bloc`, applied consistently across the app:
  - `AuthBloc` — Firebase auth status (unknown/loading/authenticated/unauthenticated/error).
  - `RideBloc` — a single state machine (`RideStatus` enum) that drives Home, Finding
    Driver, Live Tracking and Trip Completed. One BLoC instead of three because it's one
    continuous ride, not three unrelated features — screens just react to `status`.
- **Navigation:** `go_router`, with a `redirect` on `AuthBloc`'s stream so login/logout
  automatically routes to the right screen (see `core/router/app_router.dart`).
- **Structure:** feature-first (`features/auth`, `features/home`, `features/booking`,
  `features/tracking`, `features/history`), each with its own `bloc/`, `data/`,
  `presentation/`. `core/` holds theme, router, shared models, and `dummy_data.dart`.
- **Dummy data seam:** every screen reads from `core/constants/dummy_data.dart` (drop
  locations, driver, ride history, simulated car paths). Swapping in a real backend later
  means replacing that one file with repository calls — no BLoC or UI changes needed.

## Auth method: Email/Password

Used Firebase email/password instead of phone OTP. Reasoning: phone OTP needs SHA-1
fingerprints registered in the Firebase console, Play Integrity API, and (on iOS) APNs
config — all environment-specific setup that doesn't demo well on someone else's machine
in a time-boxed assignment. Email/password is real Firebase Auth (not mocked), shows the
same loading/error/session-persistence behavior, and "just works" after `flutterfire
configure`. `AuthRepository.signInOrRegister` auto-creates the account on first login so
there's no separate sign-up screen to build.

## Ride simulation

`RideBloc` uses a `Timer.periodic` (1.2s tick) to walk through a hardcoded list of
`LatLng` points from `dummy_data.dart`, emitting a new `carPosition` each tick — this is
what the assignment asks for instead of real driver GPS. When the last point is reached,
the bloc auto-transitions the status (`enRouteToPickup` → `driverArrived`, then after
"Start Trip", `tripInProgress` → `tripCompleted`).

## Setup (do this first — ~15–20 min)

```bash
flutter create . --platforms=android,ios   # generates android/ and ios/ folders
flutter pub get

# Firebase — creates a project + registers your app + writes firebase_options.dart
dart pub global activate flutterfire_cli
flutterfire configure
```

Enable **Email/Password** under Firebase Console → Authentication → Sign-in method.

### Google Maps API key

1. Get a key from Google Cloud Console with "Maps SDK for Android" (+ "Maps SDK for iOS"
   if building iOS) enabled.
2. Android — add inside `<application>` in `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY"/>
   ```
3. Also add above `<application>` in the same file:
   ```xml
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
4. iOS — add to `ios/Runner/AppDelegate.swift` (`GMSServices.provideAPIKey("YOUR_KEY")`)
   and add `NSLocationWhenInUseUsageDescription` to `Info.plist`.
5. Set `minSdkVersion 21` in `android/app/build.gradle` if it's lower.

## Screens

| Screen | Route | What it does |
|---|---|---|
| Splash | `/splash` | Checks Firebase auth state, routes accordingly |
| Login | `/login` | Email/password sign-in with validation, loading, error snackbar |
| Home | `/home` | Google Map on current location, "Where to?" sheet, dummy fare/ETA, Book Ride |
| Finding Driver | `/finding-driver` | 3.5s searching animation → dummy driver assigned |
| Live Tracking | `/tracking` | Animated car marker along a fake path, driver card, arrived → start trip → drop |
| Trip Completed | `/trip-completed` | Fare summary, back to home (resets ride state) |
| Ride History | `/history` | 6 hardcoded past rides |

## Known gaps / what I'd do with more time

- Reverse-geocode the current location into a readable pickup address (currently shows
  raw lat/lng only as a map marker).
- Persist ride history to `shared_preferences` so a completed ride actually appends to
  the list instead of the list being fully static.
- Unit tests for `RideBloc` state transitions.
