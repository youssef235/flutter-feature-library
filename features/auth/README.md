# feature_auth

Login and registration as a composable feature module.

## Public API

Import only the barrel file:

```dart
import 'package:feature_auth/feature_auth.dart';
```

It exports `AuthFeature` (the `FeatureModule` implementation), `AuthSession`
and the outgoing events `UserSignedIn`, `UserSignedOut`, `AuthFailed`.
Everything under `lib/src/` is private.

## Compose

```dart
final auth = AuthFeature()..init(featureContext); // bus + storage from core
MaterialApp(
  routes: {...auth.routes},
  initialRoute: auth.initialRoute, // /auth/login
);
```

Navigation after sign-in belongs to the host: listen to
`featureContext.eventBus.on<UserSignedIn>()` and route the user onward.

## Backend

Default is `FakeAuthRepository` (in-memory; seeded account
`demo@app.dev` / `password123`). Inject a real `AuthRepository` into
`AuthFeature(repository: ...)` to go against a live API without touching the
UI.

## Tests

`flutter test` from this directory covers the repository, the controller's
event emission and the login screen's validation and happy path.
