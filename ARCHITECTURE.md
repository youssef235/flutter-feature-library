# ARCHITECTURE

How بَنّاء builds apps from features, how a feature is written, and how an
app reaches the client's hands. Customization is the first product
feature: everything here exists so a client can choose what goes into
their app and how it looks, without anyone editing code.

## 1. Big picture

- Platform (web, dark Midnight look): the client picks a template, ticks
  components, sets colors, previews, then builds.
- Backend (separate repo): multi-tenant and shared. It stores apps
  (`{id, name, template, features, settings, createdAt, updatedAt}`),
  triggers the build workflow, receives the webhook and proxies the
  download.
- Build: GitHub Actions workflow `build-apk.yml` runs `tools/gen_app.sh`
  and `flutter build apk` with dart-defines. The result is a private
  release asset `app-<app_id>.apk` under tag `apk-<build_id>`.
- Generated app: the same `app/` host with only the enabled features,
  the client's name and colors, light by default.

## 2. The feature contract, step by step

A feature is a Flutter package under `features/<id>`. The rules:

1. Features import `app_core` only. Never another feature (rule 11).
2. Everything public is exported from one barrel
   `lib/feature_<id>.dart`. `src/` is private.
3. Behavior options are typed config plus `module.yaml`, never code edits
   (rule 9).
4. Presentation is pure UI: widgets get data and callbacks, cubits and
   repositories do the work (rule 12).
5. Colors come from theme tokens (`Midnight.*`, `MidnightTint.*`), never
   hardcoded. Text on always-dark media uses `Midnight.onDark`.
6. Tests green and analyzer clean before every push.

### 2.1 module.yaml fields

| Field | Meaning |
| --- | --- |
| `module.id`, `name`, `version`, `category` | identity (`core`, `optional`, template area) |
| `dependencies` | packages it builds on (`core`) |
| `compatible_with` | features proven to compose with it |
| `conflicts` | features it must not be mounted with |
| `provides` | capabilities other modules may rely on |
| `requires` | capabilities another module must supply |
| `files` | paths the composition engine copies |
| `configuration` | typed options, each with `options` and `default` |

### 2.2 provides and requires

A feature that needs something from another declares a capability name in
`requires` (for example `user_session`). Any module whose `provides`
lists that name satisfies it. The engine resolves the graph and refuses a
build with an unmet `requires` or a `conflicts` hit. Features still never
import the provider: the host connects them through events.

### 2.3 Events

Cross-feature talk goes through the `EventBus` in core. An event extends
`AppEvent`, is immutable, and carries a `schemaVersion` so consumers can
tolerate change. Events carry data, not display text. The host listens in
`app/lib/main.dart` and calls the receiving feature's public method.

### 2.4 Theme tokens

`MidnightThemeConfig` holds `light`, `primary` and `secondary`.
`MidnightTint.amber/sky/violet/platform` apply the client's colors.
`Midnight.bg/ink/muted/label/line/glass` follow the light flag. The
`theme_mode` feature lets the user switch light, dark or system.

### 2.5 Core utilities and tests

Money formatting and shared helpers belong in core, not in each feature
(today ten format files exist and are being merged). Every feature ships
unit tests for cubits and repositories and widget tests for screens. Fake
repositories keep a feature usable offline and in screenshots; the Spring
Boot repository is injected when `API_BASE_URL` is set.

### 2.6 Worked example: theme_mode

1. `features/theme_mode/pubspec.yaml` depends on `app_core` only.
2. `module.yaml`: id `theme_mode`, category `optional`, provides
   `appearance_switch`, configuration `default_mode` (light, dark,
   system) and `persist_choice`.
3. `theme_mode_config.dart`: `ThemeModeConfig.fromMap` parses the
   module.yaml values and rejects unknown ones.
4. `theme_mode_events.dart`: `ThemeModeChanged(mode, schemaVersion: 1)`.
5. `theme_mode_feature.dart`: extends `FeatureModule`, reads the saved
   choice from `context.storage`, `select()` saves and emits.
6. `presentation/theme_mode_screen.dart`: pure UI, three options and an
   `onSelect` callback.
7. Tests: default matches module.yaml, event is versioned and persisted,
   persistence can be disabled, bad config throws.
8. Host (`main.dart`): registers the feature, listens to
   `ThemeModeChanged` and sets `MidnightThemeConfig.light`.

## 3. Delivery package

Each completed app is delivered as AAB, APK, source and `pubspec.lock`.
The per-app keystore is handed over once, encrypted. Play App Signing is
used. `versionCode` increments automatically on each build. v1 builds are
debug-signed.

## 4. Store publishing

Publishing happens from the client's own Apple and Google accounts, with a
publishing assistant guiding them. Apple guideline 4.2.6 (apps from a
commercial template service) is handled by submitting under the client's
account, not ours.

## 5. Pricing tiers

Tiers by number of apps and features are decided by the owner. This file
records only that the backend enforces them per tenant.

## 6. External services

Notifications (FCM) and OTP providers follow the feature contract: a
capability in `provides`/`requires`, an interface in the feature, a
provider implementation injected by the host. No provider is hardcoded in
core.

## 7. Upgrade policy

`pubspec.lock` is committed. Dependency upgrades go on a separate branch
and must pass the full CI matrix. The Flutter version is pinned in the
workflows.

## 8. Testing and CI

`ci.yml` analyzes and tests on every push and pull request, with path
filters so only changed packages run. A nightly job runs the full matrix.
A negative scenario (a deliberately violating fixture) must fail loudly,
which proves the checks can fail. Budget: 2000 free minutes per month on
the private repo.

## 9. Zero manual maintenance (owner's standing rule)

No one does manual update work. Detection and fixes arrive as ready pull
requests.

- Dependency watch: `.github/dependabot.yml` opens weekly PRs for pub
  packages (core, app and every feature, minor and patch grouped) and for
  GitHub Actions versions.
- Composition safety: every PR runs the `ci.yml` per-package analyze and
  test, and the nightly run executes the full matrix. A package bump that
  breaks one feature composing with another fails there, before merge.
- Notification: a red run on main, nightly or manual opens (or comments
  on) the issue "CI is red on main" with the run link, and the owner's
  agent reports it.
- Limits: Dependabot version PRs are not auto-merged yet, and cross-feature
  composition is covered by the app's composition tests, not by a separate
  per-pair matrix.

## 10. Strong MVP bar and BYOK

Owner's definition of the strong MVP: self-serve delivery (app, admin
dashboard, backend, APK, AAB, full source), BYOK with automatic validation,
and a foundation that extends later to web, desktop and ERP.

- BYOK: the client supplies their own Firebase, Maps, Paymob and Stripe
  keys. The backend validates each key with a cheap provider call when it
  is saved and returns a clear, specific message when it is invalid. Keys
  are stored encrypted, write-only, and injected at build time or served
  by the backend. They never appear in the source delivery or in logs.
- Each external provider is a feature-contract capability (section 6), so
  swapping or adding a provider does not touch other features.
- Extensibility: features keep presentation separate from domain and data,
  so a web or desktop shell, or an ERP connector, can reuse the same
  domain and repositories.
