# feature_settings

Settings feature module: theme, language and notification preferences for
the signed-in user, composable into any host app.

## Layers

- `domain/` - `UserSettings` entity (+ `AppThemeMode`), `SettingsRepository`
  contract, `SettingsException`. Pure Dart, no Flutter, no Spring.
- `data/` - `UserSettingsDto` (the camelCase wire shape),
  `FakeSettingsRepository` (KeyValueStore-backed sample persistence),
  `SpringBootSettingsRepository` (`GET/PUT /api/v1/settings/{userId}`).
- `presentation/` - `SettingsCubit`/`SettingsState`, `SettingsScreen` and
  pure-UI section widgets (rule 12: zero logic in widgets).

## Configuration (rule 9)

`SettingsConfig` implements the `configuration` block of module.yaml:

| module.yaml key | values | default | effect |
| --- | --- | --- | --- |
| `languages` | `en_ar`, `en_only` | `en_ar` | language section visibility |
| `theme_picker` | `enabled`, `disabled` | `enabled` | appearance section visibility |
| `notifications_toggle` | `enabled`, `disabled` | `enabled` | notifications switch visibility |

`SettingsConfig.fromMap` parses the engine's string map and rejects values
outside the declared options.

## Composition

- **provides:** `user_settings`
- **requires:** nothing - the host calls `SettingsFeature.loadFor(userId)`
  when the signed-in user changes (it already forwards `UserSignedIn` for
  the profile feature).
- **emits:** `SettingsUpdated(settings)` on every saved change; the host
  applies theme and locale. No cross-feature imports.

## Backend contract

Mirrors the Spring Boot `settings` module in app-builder-backend:
`GET /api/v1/settings/{userId}` returns the saved record or the defaults
materialized server-side; `PUT` upserts. Errors are `{"message": ...}`.
