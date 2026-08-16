# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

SMTrack+ (package name `temp_noti`) is a Flutter mobile app for monitoring temperature/humidity devices ("SMTrack" and legacy hardware) across hospitals and wards, with real-time MQTT telemetry and Firebase push notifications for alerts.

## Common commands

```bash
flutter pub get                 # install dependencies
flutter analyze                 # static analysis (flutter_lints, see analysis_options.yaml)
flutter test                    # run all tests
flutter test test/widget_test.dart   # run a single test file
flutter run                     # run on a connected device/simulator
flutter build apk                # Android release build
flutter build ios                # iOS release build
```

There is currently only one placeholder test (`test/widget_test.dart`); the app does not have meaningful automated test coverage.

## Architecture

### Startup flow
`lib/main.dart` initializes the app before `runApp`: checks connectivity, sets up Firebase (`FirebaseApi`), sets a custom `HttpOverrides` (`PostHttpOverrides`), and decides the initial route (`/login` or `/`) based on a stored access token (`ConfigStorage`). `MultiBlocProvider` in `main.dart` wires up the app-wide BLoCs (`DevicesBloc`, `NotificationsBloc`, `UsersBloc`) before `App` (`lib/src/app.dart`) builds the `MaterialApp`.

### Routing
Routing is centralized in `lib/src/configs/route.dart` (`Route` class, imported with the `custom_route` alias to avoid clashing with Flutter's own `Route`). It holds a global `navigatorKey` and `scaffoldMessengerKey` used by non-widget code (e.g. `Api`) to navigate or show snackbars without a `BuildContext` — notably to force-navigate to `/login` on auth failure.

### State management: BLoC
Feature state lives under `lib/src/bloc/<feature>/` as a standard `flutter_bloc` triple: `*_bloc.dart` (`part` file linking event/state), `*_event.dart`, `*_state.dart`, states use `Equatable`. Blocs (`DevicesBloc`, `NotificationsBloc`, `UsersBloc`) call into `Api` for network I/O and expose `copyWith`-style immutable states. When adding new async operations, follow the existing pattern: catch `Exception`, emit an `isError` flag on the state, and `print` in `kDebugMode` rather than crash.

### Networking
- `lib/src/services/api.dart` — singleton `Api` (factory constructor) wrapping a single `Dio` instance. Request interceptor injects the bearer token and default options (base URL, timeouts, content-type) on every request; error interceptor auto-refreshes the access token on 401 (except on the refresh endpoint itself) and retries the original request, or clears tokens and force-navigates to `/login` via `custom_route.Route.navigatorKey` if refresh fails. All new API calls should go through this class rather than instantiating `Dio` directly.
- `lib/src/configs/url.dart` — `AppUrl.baseUrl` is the single source of truth for the API base URL.
- `lib/src/constants/timer.dart` — connect/receive timeout constants used by `Api`.
- `lib/src/services/network.dart` — `PostHttpOverrides`, a custom `HttpOverrides` set globally in `main.dart`.
- `lib/src/services/mqtt.dart` — `MqttService` wraps `mqtt_client` for live temp/humidity streaming (`messageStream`). Topic naming for a device is derived from its ID prefix (`getDevice`: `iTS...` → `items/<version>`, else `etemp/<version>`). Broker config is in `lib/src/configs/mqtt_config.dart`.
- `lib/src/services/firebase_api.dart` — `FirebaseApi` handles FCM permission requests, foreground message display (via `ShowSnackbar`), background message handling, and topic subscribe/unsubscribe (with APNs-token retry logic on iOS, since `subscribeToTopic` requires an APNs token to exist first on iOS).

### Auth/session storage
`lib/src/widgets/utils/preference.dart` (`ConfigStorage`) wraps `shared_preferences` for access/refresh tokens, user id/role, and MQTT topic names (including a separate `-legacy` topic for SERVICE/SUPER roles and a `-door` topic). User role (`SERVICE`, `ADMIN`, `LEGACY_ADMIN`, `USER`, `LEGACY_USER`, `GUEST`, `SUPER`) drives which MQTT topic and notification defaults a user gets on login — see `Api.checkLogin` in `api.dart` for the role → topic mapping.

### Legacy vs. current devices
Many models/services/widgets have parallel "legacy" counterparts (e.g. `models/devices.dart` vs `models/legacy_device.dart`, `getNotification` vs `getLegacyNotification`, `widgets/home/machine_list.dart` vs `machine_legacy.dart`). This reflects two device generations/APIs (`/log/...` vs `/legacy/...` endpoints) coexisting in the fleet — check which family a screen/widget belongs to before extending it, and mirror changes into both families where behavior should stay consistent.

### UI structure
- `lib/src/pages/` — one file per screen, registered in `route.dart`.
- `lib/src/widgets/<feature>/` — widgets grouped by the page/feature that uses them (`home`, `device`, `login`, `notification`, `legacy`, `setting`, `utils`).
- `lib/src/widgets/utils/responsive.dart` — `Responsive.init(context)` is called once in `App.build`; used for responsive sizing throughout.
- `lib/src/constants/style.dart` and `color.dart` — shared `ThemeData` pieces and color constants.
- Custom font family `Anuphan`; snackbars are shown via `awesome_snackbar_content` through `lib/src/widgets/utils/snackbar.dart`.

### Firebase
`lib/firebase_options.dart` is generated (FlutterFire CLI) — regenerate rather than hand-edit if Firebase project config changes. `firebase.json` configures Crashlytics/App Distribution at the project root.
