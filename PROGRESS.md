# Progress

Living tracker for the feature library. Updated with every push - this file
is the durable reference for what is done, what is next, and the rules every
feature follows.

## Rules (standing, from Youssef 26 Nov 2026)

1. **Every feature is internally layered** - `screens/`, `widgets/`,
   `logic/` (controllers/state), `data/` (repositories/models) under
   `lib/src/`, never one big file.
2. **This file is updated with every push.**
3. **Production grade.** Real future projects will be built on this library:
   full tests, docs, and analyzer-clean code in every feature, no shortcuts.
4. State management: awaiting confirmation (expected Bloc). Do not refactor
   until confirmed.
5. The composability contract from README.md always applies: features depend
   on `app_core` only, never on each other; one public barrel per feature.

## Done

- **26 Nov - Day 1:** mono-repo scaffold; `app_core` (theme/design tokens,
  ApiClient, KeyValueStore, EventBus, FeatureModule contract); `feature_auth`
  (login + registration, validation, repository contract with fake default,
  UserSignedIn/UserSignedOut/AuthFailed events); demo app composing auth
  end-to-end. 17 tests green, analyzer clean. main at 91fb3be.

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

- State management library (Bloc expected - confirm before batch 2).
- Internal restructure of feature_auth into screens/widgets/logic/data once
  the state management choice lands.
