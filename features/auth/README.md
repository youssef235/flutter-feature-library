# feature_auth

Login and registration as a composable feature module, built on Clean
Architecture layers and Bloc/Cubit state management.

## Internal structure

```
lib/
  feature_auth.dart        PUBLIC API - the only file a host may import
  src/
    data/                  repository implementations, DTOs
      repositories/fake_auth_repository.dart      in-memory default (user@banna.app / password123)
      repositories/spring_boot_auth_repository.dart  production impl against the Spring Boot API
      dto/auth_session_dto.dart      wire format, isolated from the domain entity
    domain/                entities + repository contracts (pure Dart, no Flutter)
      entities/auth_session.dart
      repositories/auth_repository.dart  the contract + AuthException
    presentation/          Cubit + UI
      cubit/                 AuthCubit + AuthState (Bloc/Cubit)
      screens/               LoginScreen, RegisterScreen
      widgets/               shared fields, submit button, error banner
```

## Public API

```dart
import 'package:feature_auth/feature_auth.dart';
```

Exports `AuthFeature` (the `FeatureModule`), `AuthSession`, the
`AuthRepository` contract with its two implementations, and the outgoing
events `UserSignedIn`, `UserSignedOut`, `AuthFailed`.

## Compose

```dart
final auth = AuthFeature()..init(featureContext); // bus + storage from core
MaterialApp(routes: {...auth.routes}, initialRoute: auth.initialRoute);
```

Navigation after sign-in belongs to the host: listen to
`featureContext.eventBus.on<UserSignedIn>()` and route the user onward.

## Backend pairing

`SpringBootAuthRepository` targets the platform backend:
`POST /api/v1/auth/login` and `/register`, bodies `{email, password}` /
`{displayName, email, password}`, response
`{userId, email, displayName, token}`, Spring error body `{"message": ...}`
surfaced to the user. `FakeAuthRepository` keeps previews and tests
backend-free.

## Tests

`flutter test` covers the repositories (fake + Spring DTO mapping + error
shape), the cubit's state transitions and event emission, and the login
screen's validation, error path and happy path.
