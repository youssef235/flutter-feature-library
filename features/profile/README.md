# feature_profile

Profile feature module: view and edit the signed-in user's profile.
Composable into any host app through the standard `FeatureModule` contract.

## Layers (standing rule 1)

- `lib/src/domain/` - `UserProfile` and `UserIdentity` entities,
  `ProfileRepository` contract. Pure Dart.
- `lib/src/data/` - `UserProfileDto` (Spring wire shape, isolated from the
  entity), `FakeProfileRepository` (KeyValueStore-backed, offline),
  `SpringBootProfileRepository` (`GET/PUT /api/v1/profiles/{id}`).
- `lib/src/presentation/` - `ProfileCubit` + `ProfileState`, screens and
  widgets. Widgets are pure UI (rule 12): they render cubit state and
  forward user events only.

## Events

- Incoming (forwarded by the host, never by importing the auth feature):
  `ProfileFeature.onUserSignedIn(UserIdentity)` and
  `ProfileFeature.onUserSignedOut()`.
- Outgoing: `ProfileUpdated(profile)` on the shared `EventBus`.

## Configuration (standing rule 9)

Declared in `module.yaml`: `editable_fields` (name_only / name_and_phone /
full, default full) and `avatar` (enabled / disabled, default enabled).

## Tests

`flutter test` in this package: repository persistence and isolation,
cubit state transitions and bus emission, and a widget test for the loaded
profile screen.
