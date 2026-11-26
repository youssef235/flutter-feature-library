# Progress

Living tracker for the feature library. Updated with every push - this file
is the durable reference for what is done, what is next, and the rules every
feature follows.

## Rules (standing, from Youssef 26 Nov 2026)

1. **Clean Architecture is the core standard.** Every feature is internally
   layered - `data/` (repositories, DTOs, models), `logic/` (Cubits/Blocs),
   `screens/`, `widgets/` under `lib/src/` - and documented in its README.
2. **State management: Bloc/Cubit** (confirmed). Cubit where a full Bloc is
   overkill.
3. **Backend pairing: Spring Boot.** Every feature's data layer is designed
   against a Spring Boot REST API: DTOs isolated from domain models, Spring
   error shapes surfaced, bearer-token handling via the core ApiClient.
4. **Accuracy over speed.** One or two precise features a day beat five
   sloppy ones; the daily target is quality-gated, not quota-gated.
5. **Conflict-watch is a first-class duty.** Before every push: version
   conflicts, feature-to-feature composition conflicts, and backend
   integration conflicts are checked, and every new feature is
   composition-tested in the demo app mounted with the existing features.
6. **Rules apply retroactively.** Anything already pushed that breaks a rule
   gets fixed in the next batch.
7. **This file is updated with every push.**
8. **Production grade.** Real future projects will be built on this library.
   Deep self-review (edge cases, races, error paths) and tests BEFORE each
   push, as if an external senior review will follow.
9. **Composition + configuration.** Every feature exposes a declared, typed
   configuration contract passed at mount time, so each assembled app
   customizes it without touching code (auth: email / phone / name+password /
   social; payments: online / cash / both). Options documented in the
   feature README.
10. The composability contract from README.md always applies: features depend
   on `app_core` only, never on each other; one public barrel per feature.

## Done

- **26 Nov - Day 1:** mono-repo scaffold; `app_core` (theme/design tokens,
  ApiClient, KeyValueStore, EventBus, FeatureModule contract); `feature_auth`
  (login + registration); demo app composing auth end-to-end.
- **26 Nov - Day 1, restructure:** `feature_auth` rebuilt to the confirmed
  standards: Clean Architecture layers (data/logic/screens/widgets),
  AuthCubit replaces the ChangeNotifier controller, `SpringBootAuthRepository`
  added (DTO isolated from the domain model, Spring error body surfaced),
  shared form widgets extracted. Core's ApiClient now surfaces Spring
  `{"message": ...}` error bodies. 20 tests green across the three packages,
  analyzer clean.

## Next batches (in order)

1. Profile - view/edit user profile; consumes UserSignedIn, first cross-feature
   event consumer.
2. Settings - theme mode, locale, about; persists through KeyValueStore.
3. Onboarding - multi-page intro with skip, completion flag in storage.
4. Notifications - local notifications shell behind an interface.
5. Payments stub - payment method list + checkout flow contract (no live PSP).
6. Chat - conversation list + thread UI behind a ChatRepository contract.
7. Maps - map view + place picker behind a MapProvider contract.

## Pending decisions

- None open. State management confirmed: Bloc/Cubit. feature_auth restructure
  completed the same day.

## Retroactive work queued

- feature_auth configuration contract (AuthConfig: identifier mode, optional
  social login) - lands with batch 2 per the retroactive-application rule.
