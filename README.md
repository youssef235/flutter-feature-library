# flutter-feature-library

A growing library of **independently composable Flutter features**. The bet
behind this repo: apps should be assembled from pre-built, tested feature
modules - not regenerated from scratch every time. Each feature works on its
own and snaps into any host app that speaks the contract below.

## Layout

```
core/            app_core - shared foundation every feature builds on
features/auth/   feature_auth - login & registration (first feature)
app/             demo_app - host app that composes the features
```

## Standing rules (read first)

**Every work session on this repo starts here: read this file and
PROGRESS.md fully before any change or new feature, verify the planned work
conflicts with nothing in them, then work.** This is the unbreakable first
step - it is how the project stays consistent even when whoever works on it
has zero prior context.

1. **Clean Architecture is the core standard.** Every feature is internally
   layered (`data/`, `logic/`, `screens/`, `widgets/` under `lib/src/`) and
   documented in its own README.
2. **State management: Bloc/Cubit** - Cubit where a full Bloc is overkill.
3. **Backend pairing: Spring Boot.** Data layers are designed against the
   platform's Spring Boot REST API: DTOs isolated from domain models, Spring
   error shapes surfaced, tokens handled through the core `ApiClient`.
4. **Composability is the hard rule** - the contract below is never broken.
5. **Accuracy over speed.** One or two precise features a day beat five
   sloppy ones; the daily target is quality-gated, not quota-gated.
6. **Conflict-watch before every push:** version conflicts, feature-to-feature
   composition conflicts, backend integration conflicts. Every new feature is
   composition-tested in the demo app mounted with the existing features.
7. **Rules apply retroactively** - anything already pushed that breaks a rule
   gets fixed in the next batch.
8. **Production grade.** Real projects get built on this library. Deep
   self-review (edge cases, races, error paths) and tests before each push,
   as if an external senior review will follow.
9. **Every feature has a declared configuration contract.** Composition plus
   configuration: each feature exposes a typed config object passed at mount
   time (`AuthFeature(config: ...)`) so every assembled app customizes it
   without touching code - e.g. auth by email, phone, name+password only, or
   social login; payments online, cash only, or both. The options are
   documented in the feature's README.
10. **PROGRESS.md is updated with every push.**

## The composability contract

Three rules keep every feature independently composable:

1. **One shared core.** Features depend on `app_core` for theme/design
   tokens, networking (`ApiClient`), storage (`KeyValueStore`), the event
   bus and navigation contracts. Features never rebuild these themselves.
2. **Features never import each other.** Cross-feature communication happens
   only through `EventBus` events (each feature declares its outgoing events
   in its public API) or through the host app's routing.
3. **One declared public API per feature.** Each feature exposes a single
   barrel file (`feature_<name>.dart`) exporting its `FeatureModule` and its
   event contracts. Everything under `lib/src/` is private.
4. **Clean Architecture inside every feature.** `lib/src/` is layered into
   `data/` (repositories, DTOs, models), `logic/` (Bloc/Cubit state
   management), `screens/` and `widgets/`. Data layers are designed against
   the platform's Spring Boot REST API.
5. **Composition is tested, not assumed.** A feature is only done when the
   demo app mounts it alongside the existing features and every test passes.
   Accuracy over speed: one or two precise features beat five sloppy ones.

## Composing features in a host app

```dart
final eventBus = EventBus();
final context = FeatureContext(eventBus: eventBus, storage: InMemoryKeyValueStore());

final features = <FeatureModule>[
  AuthFeature()..init(context),
  // new features get added here - nothing else changes
];

MaterialApp(
  theme: AppTheme.light(),
  routes: {for (final f in features) ...f.routes},
);
```

`app/` is a working example: it runs the auth feature and reacts to
`UserSignedIn` by swapping in its own home screen.

## Adding a new feature

1. `flutter create --template=package --project-name feature_<name> features/<name>`
2. Depend on `app_core` via `path: ../../core` - and on nothing outside the
   package except pub packages.
3. Implement `FeatureModule` (`id`, `title`, `routes`, `initialRoute`,
   `init(FeatureContext)`).
4. Declare incoming/outgoing events in the barrel file's doc comment.
5. Add tests (`flutter test` must pass in the feature directory) and a
   feature README.
6. Wire it into `app/` to prove it composes.

## Development

```bash
cd core && flutter pub get && flutter test
cd features/auth && flutter pub get && flutter test
cd app && flutter pub get && flutter test && flutter run
```

## Features

| Feature | Package | Status |
|---|---|---|
| Authentication (login / register) | `feature_auth` | done |

See PROGRESS.md for the live tracker of done work and the next batches.
