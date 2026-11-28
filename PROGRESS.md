# Progress

Living tracker for the feature library. Updated with every push - this file
is the durable reference for what is done, what is next, and the rules every
feature follows.

## Rules (standing, from Youssef 26 Nov 2026)

1. **Clean Architecture is the core standard.** Every feature is strictly
   layered `data/` (repository implementations, DTOs), `domain/` (entities,
   repository contracts - pure Dart), `presentation/` (Cubits/Blocs,
   screens, widgets) under `lib/src/` - and documented in its README.
   (Layer naming confirmed by Youssef 26 Nov 2026: data / domain /
   presentation.)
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
11. **The backend is a parallel track** (Youssef, 26 Nov 2026). A feature is
   not done when its Flutter side is done: it also gets its Spring Boot
   backend in the separate backend repo (same standards), and frontend and
   backend are tested together. Time between feature batches goes to
   integration testing: composing finished features, backend+frontend
   integration, swapping screens and module combinations, recording
   pass/fail. Feature order: core features every app needs first, then
   specialized (services, analytics, delivery, finance...).

Reinforcement (Youssef, 26 Nov 2026): top priority is accuracy and clean
code to international clean-code standards; the goal is a product worthy of
real-world use and global-market release. Strengthens rules 4 and 8 -
no rule change.

## Done

- **26 Nov - Day 1:** mono-repo scaffold; `app_core` (theme/design tokens,
  ApiClient, KeyValueStore, EventBus, FeatureModule contract); `feature_auth`
  (login + registration); demo app composing auth end-to-end.
- **26 Nov - Day 1, restructure:** `feature_auth` rebuilt to the confirmed
  standards: Clean Architecture layers, AuthCubit replaces the
  ChangeNotifier controller, `SpringBootAuthRepository` added (DTO isolated
  from the domain entity, Spring error body surfaced), shared form widgets
  extracted. Core's ApiClient now surfaces Spring `{"message": ...}` error
  bodies. 20 tests green across the three packages, analyzer clean.
- **26 Nov - layer naming fix:** `feature_auth` relayered to strict
  `data/` / `domain/` / `presentation/`: entities and the repository
  contract moved to `domain/`, repository implementations and DTOs under
  `data/`, cubit + screens + widgets under `presentation/`. Confirmed by
  Youssef's voice note the same day; applied retroactively per rule 6.
  21 tests green, analyzer clean.

- **26 Nov - overnight design phase (complete, launch scope):** the whole
  project designed in the approved midnight-glass system and archived under
  `design/` as the official visual reference for implementation - platform
  12, shared-core 8, restaurant 18, store 16, bookings 13, wallet 14
  (incl. mandatory PIN/biometric), education 15, admin dashboard 15
  (desktop web, indigo). 111 physical renders cover every launch-scope
  screen of SCREEN_MAP.md (the 8 future-flagged platform screens stay
  deferred); per-template indexes live in `design/README.md`. (Recorded
  retroactively per rule 10; the design pushes landed through the night.)
- **26 Nov - composition integration harness (user's #1 priority):**
  `app/test/composition_test.dart` proves the composition contract with 15
  tests across four gates: mount contract (init, routes, initialRoute),
  cross-feature composition (unique ids, no route collisions, combined
  route table), the EventBus channel (UserSignedIn/AuthFailed reach host
  subscribers), and module.yaml conformance (required keys, id/version,
  resolvable dependencies, satisfiable requires, no mounted conflicts,
  valid configuration defaults, files on disk). Every future feature joins
  the harness with one line. 39 tests green across core/auth/app, analyzer
  clean.

- **26 Nov - batch 2, profile feature (Flutter side):** `feature_profile`
  lands - view/edit profile with strict data/domain/presentation layering,
  ProfileCubit, pure-UI screens (rule 12), typed config in its
  `module.yaml` (editable_fields, avatar), and the first cross-feature
  event consumption: the demo host maps `UserSignedIn` onto the profile
  feature's declared incoming contract (`onUserSignedIn(UserIdentity)`),
  proving features compose without importing each other. Core's ApiClient
  gained `putJson` for profile updates. Composition harness now covers two
  mounted features (auth + profile) - profile's `requires: user_identity`
  resolves against auth's `provides`. 46 tests green across
  core/auth/profile/app, analyzer clean everywhere. The Spring Boot
  profile module (rule 11) and the AuthConfig retrofit are queued next.

## Adopted guidance (26 Nov 2026)

From a strategy consultation Youssef shared (ChatGPT conversation, applied
the same day). Adopted as guidance; the standing rules above are unchanged.

- **Module Manifest spec adopted.** Every feature ships a `module.yaml`
  (id, version, dependencies, compatible_with, conflicts, provides,
  requires, files, configuration). `feature_auth`'s manifest landed in the
  same push; every new feature ships one from day one.
- **Version locking adopted as policy.** Builds resolve pinned versions and
  record a per-build lockfile; "latest" is never pulled.
- **Composition-engine expectations recorded.** Dependency resolution is
  declared in manifests and decided before build time (auto-add / ask the
  user / declared degraded mode), never improvised during assembly.
- **Phased platform roadmap recorded** in README: core platform (registry,
  manifests, resolver, generator, APK build) then app templates, then UX,
  then delivery, then expansion.
- **Honest competitive positioning recorded:** compete on speed, simplicity
  and the finished result plus source-code ownership - not on visual-editing
  breadth (FlutterFlow's edge).
- **Platform-level advice recorded as future direction only:** build
  workers/queues, billing, hosting, secrets management, marketplace, iOS
  pipeline.

- **26 Nov - auth backend (rule 11, retroactive):**
  [app-builder-backend](https://github.com/youssef235/app-builder-backend)
  created; auth module mirrors feature_auth with the same
  data/domain/presentation discipline: pure domain (User, UserRepository
  contract, AuthService, ports), JPA/BCrypt/JJWT adapters in data,
  controller + DTOs + {"message": ...} error handler in presentation.
  Contract: POST /api/v1/auth/register (201) and /login (200) matching
  AuthSessionDto. 14 backend tests green (domain unit + MockMvc contract).
  Live frontend+backend integration test still queued - needs a deployed
  instance or local run alongside the demo app.

## Next batches (in order)

Per rule 11 every batch now ships the feature's Spring Boot backend too,
tested together with the Flutter side.

1. Profile - view/edit user profile; consumes UserSignedIn, first cross-feature
   event consumer. Ships with its `module.yaml` from day one.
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
  Its `module.yaml` already declares the target configuration options.
- feature_auth `compatible_with` in `module.yaml` fills in as features land
  and composition is proven in the demo app.

---

## 2026-11-26 - Web deployment pipeline (rule: platform goes to the web)

User directive (WhatsApp VN, 3:34 AM): the platform goes to the web now; every
feature added appears on the live site directly; free hosting that does NOT
disconnect from inactivity; backend on a free server (or GitHub-based) until a
private server later; $0 spend approved.

### Deploy stack (decided 2026-11-26, evidence-based)

- **Web demo: GitHub Pages** (https://youssef235.github.io/flutter-feature-library/)
  via `.github/workflows/deploy-web.yml`. Every push to main rebuilds and
  publishes. Free forever, never sleeps, no card, same GitHub account.
  The build reads the `BACKEND_URL` repository variable: empty = in-memory
  fake repository (demo works offline); set = live Spring Boot API.
- **Backend: SnapDeploy free tier** (no card, GitHub SSO) - pending deploy
  quota reset (~11:30 EET 2026-11-26). Free-tier reality (verified on their
  docs 2026-11-26): sleeps after ~15 min without traffic; only a browser
  visit to the container URL wakes it (~60s); scripts/cron cannot wake it;
  100 container-hours/month shared, 10 deploys/day. Honest consequence:
  at $0 the backend is wake-on-demand, not always-on. True always-on at $0
  requires a card on Render (kept warm by cron pings) or a $5+/mo plan.
- **Database: Neon Postgres free tier** (Frankfurt). Autosuspends when idle,
  wakes in under a second on the first query.

### Hosts evaluated and rejected on 2026-11-26 (all checked live)

- Render free: mandatory add-card wall even on the $0 plan.
- Hugging Face Spaces: Docker hosting requires paid PRO.
- ClawCloud Run ($5/mo gift credit, no card, no sleep): platform DNS
  unreachable at evaluation time (NXDOMAIN); revisit when it recovers.
- Back4app Containers free: container and URL expire 60 minutes after deploy.
- SnapDeploy Always-On ($12/mo), Koyeb ($29 card hold), Fly/Oracle/Northflank
  (card required): violate the $0/no-card constraint.

### Daily flow change

Every feature batch now also ships to the live site: the Pages workflow is
automatic on push; the backend redeploys via SnapDeploy deploy-on-push.

## 2026-11-26 - Standing rule 12: presentation purity (design-AI ready)

Youssef's directive (WhatsApp, ~04:50 EET): UI and widgets must be
completely separated from any logic, because the platform will later offer
sending design files to an AI inside the system that improves each app's
design per the client's wishes - edits must touch ONLY the app's design
layer, never data/domain/state. Recorded as README standing rule 12 and
applied to all generated code from this date: widgets render Cubit state and
forward events only; theming isolated per feature.

## 2026-11-26 - SCREEN_MAP.md: complete project screen inventory

Youssef asked for the full screen/UI map of the whole project, current and
future, detailed per feature, including the newly defined generated-app
admin dashboard feature (every generated app ships with a web admin
dashboard). Recorded as SCREEN_MAP.md: 20 platform screens (14 launch + 6
future), 21-26 screens per generated-app template across the 5 templates,
and 15 admin dashboard screens - 151 logical screens total, built once as
composable modules and themed per template.

## 2026-11-26 07:00 - Backend contract alignment (camelCase) + profile backend live in app-builder-backend

- `UserProfileDto` wire keys switched from snake_case to camelCase (`displayName`, `avatarUrl`) to match the platform convention set by `AuthSessionDto`. All future DTOs on both sides are camelCase.
- Spring Boot profile module landed in app-builder-backend (`d3f0850`): `GET/PUT /api/v1/profiles/{id}`, seed-from-identity via auth's `UserRepository.findById`, 404/400 `{"message"}` errors, 24 backend tests green including MockMvc contract tests that mirror the Flutter DTO shape.
- feature_profile is now the first module complete under rule 11: Flutter feature + Spring Boot module, both tested against the same contract.

Known debt (both repos): JWTs are issued at login but not verified per-request yet; security filter is the next hardening task.

## 2026-11-26 07:05 - AuthConfig retrofit (module.yaml config is now real)

The `auth` feature's declared configuration contract is implemented, closing the last placeholder from batch 1:

- `AuthConfig` + `IdentifierMode` (email / phone / namePassword / social) with `fromMap` parsing of the module.yaml string form and rejection of undeclared values. Defaults match module.yaml exactly.
- `AuthFeature(config: ...)` takes the config at mount time (rule 9); module.yaml `status: retrofit queued` notes removed.
- Login and register screens adapt to the mode: identifier field label/keyboard/validation (email format, E.164-ish phone, username >= 3), namePassword registration drops the separate name field (username doubles as display name), social mode replaces the form with the social section, `socialLogin: true` surfaces it alongside the form. Social taps announce the state honestly ("coming soon") - no fake OAuth.
- Repository contract generalized from `email` to `identifier`; the wire to Spring Boot is unchanged (`email` key, documented in SpringBootAuthRepository - non-email modes are Fake-only until backend endpoints exist). Fake normalizes emails case-insensitively, other identifiers pass through trimmed.
- Tests: 67 green across core/auth/profile/app (auth 14 -> 23: config parsing, per-mode widget tests). Analyzer clean everywhere.

## 2026-11-26 07:26 - Batch 3 Flutter side: feature_settings

Third feature module, config-real from day one:

- `features/settings/` full data/domain/presentation: `UserSettings` + `AppThemeMode`, `SettingsRepository` contract, `UserSettingsDto` (camelCase wire), `FakeSettingsRepository` (KeyValueStore-backed, `_simulateLatency` zero-latency short-circuit like profile's - FakeAsync zones never fire timers), `SpringBootSettingsRepository` (`GET/PUT /api/v1/settings/{userId}`), `SettingsCubit`/`SettingsState`, `SettingsScreen` + pure-UI section widgets.
- `SettingsConfig` implements module.yaml configuration from day one (languages en_ar/en_only, theme_picker, notifications_toggle), with `fromMap` parsing + rejection of undeclared values - same discipline as AuthConfig.
- Composition: provides `user_settings`, requires nothing; host calls `loadFor(userId)` on sign-in; emits `SettingsUpdated`, which the demo host now applies live (themeMode + locale on MaterialApp) - the first host reaction to a feature event beyond navigation.
- Registered in the composition harness (one line) and mounted in the demo app; home feature tiles are now tappable into each feature's initial route and carry Arabic titles.
- Tests: 85 green across core/auth/profile/settings/app (settings 18: config parsing, per-user persistence, cubit event emission, config-shaped screen tests). Analyzer clean everywhere.

Backend half (Spring Boot settings module) is next, per rule 11.

## 2026-11-26 08:10 - Batch 4 Flutter side: feature_notifications

Fourth feature module, design-grounded (shared-core/core-7):

- `features/notifications/` full data/domain/presentation: `AppNotification`, `NotificationsRepository` contract (fetch + markAllRead), `AppNotificationDto` (camelCase + `{"notifications": [...]}` envelope), `FakeNotificationsRepository` (seeded Arabic demo inbox with today/yesterday buckets, read state persisted, zero-latency short-circuit), `SpringBootNotificationsRepository` (`GET /api/v1/notifications/{userId}`, `POST .../read-all`).
- `NotificationConfig` real from day one: `grouping: by_day|flat`, `mark_all_button: enabled|disabled`, `fromMap` parsing + rejection.
- Arabic RTL inbox per the design: اليوم/أمس/day sections, unread dots, relative times (قبل ٥ د / قبل ٣ س / أمس), "قراءة الكل" only when unread exists and the config enables it, empty state.
- Emits `UnreadNotificationsChanged(count)` for host badges; host calls `loadFor(userId)` on sign-in (settings pattern). The cubit owns the current user id - no ids through the UI layer.
- Registered in the composition harness + mounted in the demo app.
- Tests: 106 green across core/auth/profile/settings/notifications/app (notifications 21: config, DTO round-trip + malformed rejection, fake persistence, cubit events, config-shaped screen tests, display-helper units). Analyzer clean everywhere.

Backend half (Spring Boot notifications module) is next, per rule 11.

## 2026-11-26 08:15 - Batch 5: bearer token wiring for the shared ApiClient

- `HttpApiClient.bearerToken`: the host sets it from the auth session on `UserSignedIn` and clears it on `UserSignedOut`; every request then carries `Authorization: Bearer <jwt>`. Features never see or handle tokens.
- Demo host: one shared `HttpApiClient` flows into `FeatureContext` and every feature's Spring Boot repository, so all features call the backend as the signed-in user.
- Core +2 tests (header attached when set, absent when signed out): 108 Flutter tests green total, analyzer clean everywhere.

Backend counterpart: same-batch commit on app-builder-backend verifies the JWT per request and guards feature routes by ownership.

## 2026-11-26 09:05 - Batch 6: catalog feature (menu browsing + dish customization)

First template feature (restaurant designs r2-menu / r3-dish), Flutter side:

- `features/catalog`: domain `Restaurant/MenuCategory/MenuItem/SizeOption/ExtraOption/RestaurantMenu` + `DishSelection` (size required-when-present, extras, quantity, all price math in the domain - widgets never compute); `CatalogRepository` + `CatalogException`; `CatalogCubit` (load, category filter, open/customize, confirm); `DishAddedToCart` event for the future cart feature (composition by events, no imports).
- Screens: menu (restaurant header, category tabs, dish cards) + dish detail (sizes إجباري, extras اختياري, quantity, live-total add bar) - Arabic RTL, pure UI (rule 12), material_ui widgets, RadioGroup for sizes.
- `CatalogConfig` from day one (ratings/calories visible|hidden); module.yaml declares it; composition harness mounts it (one line).
- Fakes seed the exact design menu (مطعم الشرق, 5 dishes); demo app mounts the feature and loads it on sign-in.
- 17 new tests: 125 Flutter total green, analyzer clean everywhere.

Backend counterpart in app-builder-backend (same batch): `catalog` module serves `GET /api/v1/catalog/restaurants/{id}/menu` with the same seed data.

## 2026-11-26 09:22 - Batch 7: cart feature (design r5-cart)

- `features/cart`: domain `CartEntry` (merge by customization signature: item + size + extras; summary line "وسط + جبنة زيادة"), `Coupon`, `Cart` (subtotal/discount/delivery/service/total - all math in the domain); `CartRepository` per-user; `CartCubit` with an explicit incoming contract `addDish` the host forwards catalog events onto (features never import each other - verified again here); `CheckoutRequested` outgoing event for the future checkout feature.
- Cart screen per design r5: entries with steppers, تفريغ action, promo field with inline rejection, totals card (discount row only with a coupon), checkout bar with live total, empty state. Pure UI, material_ui.
- `CartConfig` from day one (coupons enabled/disabled, service_fee charged/free); module.yaml declares it; harness mounts it.
- Core ApiClient gained `deleteJson` (204-safe) for the clear endpoint.
- Demo app: cart mounted, `DishAddedToCart` forwarded host-side, `loadFor` on sign-in.
- 179 Flutter tests green total (cart +14, harness +10 gates), analyzer clean everywhere.

Backend counterpart in app-builder-backend (same batch): `cart` module, JWT + ownership-guarded.

## 2026-11-26 10:00 - Batch 8: orders feature (designs r6-checkout / r9-confirm / r12-orders)

- `features/orders`: domain `Order` (status -> Arabic labels جارية/في الطريق/اتسلّم/ملغي, `statusLabel` + `orderNumber` owned by the domain), `OrderLine`, `CheckoutCart` (incoming contract - the orders feature never imports the cart), `CheckoutDraft` (delivery speed fees سريع 15 / عادي 8 / استلام 0, total math in the domain, rule 12); `OrdersRepository` + `OrdersException`; fake + Spring Boot repositories mirroring the backend envelope field-for-field.
- `OrdersCubit`: `loadFor` (per-user history), `beginCheckout` (host-forwarded cart snapshot), speed/notes choices, `confirm` -> place + `OrderPlaced` on the bus for the host.
- Screens: checkout (address المنزل, speed options, فيزا ٤٢١٠, notes, totals card), confirm (تم استلام طلبك! + order number), orders history (جارية/سابقة tabs) - Arabic RTL, pure UI, material_ui.
- `OrdersConfig` from day one (history visible|hidden); module.yaml declares it; harness mounts it.
- Demo app: orders mounted; host wires the full composition loop with zero feature imports - `CheckoutRequested` -> host snapshots cart state into `onCheckoutRequested` and navigates to checkout; `OrderPlaced` -> host clears the cart and shows confirmation. The batch-7 "no listener yet" contract is now consumed.
- New harness test proves the loop end-to-end: add to cart -> checkout event -> draft with exact lines/subtotal -> confirm -> `OrderPlaced` + order in history.
- 192 Flutter tests green total (orders +13, harness +11 gates incl. the flow test), analyzer clean everywhere.

Backend counterpart in app-builder-backend (same batch): `orders` module, JWT + ownership-guarded.

## 2026-11-26 10:35 - Batch 9: order detail + live tracking (designs r11 / r10)

- Contract upgrade (both sides, same batch): order lines now carry `customization` + `unitPrice`; the request sends `discount`/`deliveryFee`/`serviceFee`/`couponCode` and the server computes subtotal and total - a client-sent total no longer exists in the contract (proved by a test that asserts 276 = 320 - 64 + 15 + 5 without any client total).
- Backend: `TrackingStep` timeline derived from status + placedAt (offsets 0/6/15/27 min from design r10, "متوقع" on the pending delivery step), `Courier` while ON_THE_WAY (محمد سامي ★٤.٩ دراجة نارية رقم ٤٥٢١), `ArabicTime` labels (٩:٥٨ م / الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م), Arabic-Indic order numbers (#١٠٤٣). Cancelled orders return no timeline.
- Flutter: `OrderLine.customization/unitPrice/lineTotal`, `Order.subtotal/discount/deliveryFee/serviceFee/couponCode/placedLabel/steps/courier`, `deliveryAndService` grouping; DTO mirrors the new envelope field-for-field; order numbers render in Arabic-Indic digits.
- Screens: order detail r11 (items with customization + line prices, totals card المجموع الفرعي/الخصم/التوصيل + الخدمة/الإجمالي المدفوع, address + payment, track CTA only for ongoing orders) and tracking r10 (courier card + 4-step timeline with done/current/upcoming). Order cards navigate to detail; إعادة الطلب/مساعدة render disabled until their features land (ro4-support, reorder event).
- Host mapping upgraded: cart entries forward `customizationSummary` + `unitPrice` into the checkout snapshot, so placed orders carry real prices end-to-end.
- 197 Flutter tests green total (orders +5 incl. dto timeline/courier parse, detail, tracking, card-tap navigation), backend 75 green, analyzer clean everywhere.

## 2026-11-26 11:05 - Batch 10: favorites feature (design r14)

- `features/favorites`: domain `FavoriteItem` (id/name/price/rating); `FavoritesRepository` per-user with idempotent add; `FavoritesCubit` (load, incoming contract `onDishFavorited`, remove, addToCart); `FavoriteAddToCartRequested` event - the host maps it onto the cart's contract, favorites never imports the cart.
- Screen r14: المفضلة header + count (٦ أصناف), cards with name/price/★ rating/أضف للسلة, remove via heart icon, empty state. Arabic RTL, pure UI (rule 12), material_ui.
- `FavoritesConfig` from day one (ratings visible|hidden); module.yaml declares it; harness mounts it.
- Fake seeds the exact six r14 dishes (برجر كلاسيك ٨٥ ★٤.٨ → عصير مانجو طازج ٣٠ ★٤.٥); zero-latency for deterministic harness tests.
- New harness test proves the composition: tap أضف للسلة -> host-mapped event -> cart entry with the right name and price.
- Demo app: favorites mounted, `loadFor` on sign-in, event forwarded host-side.
- 208 Flutter tests green total (favorites +11, harness +10 gates incl. the flow test), analyzer clean everywhere.

Backend counterpart in app-builder-backend (same batch): `favorites` module, JWT + ownership-guarded.

## 2026-11-26 11:40 - Batch 11: rating feature (design r13)

- `features/rating`: domain `RatingContext` (the host's incoming contract: order + restaurant + preformatted Arabic labels + optional courier) and `OrderRating` (food/courier stars, design tag catalog الأكل طازج/وصل ساخن/التغليف ممتاز/الكمية كافية/الصوص حلو, tip presets ٥/١٠/١٥ ج - tip is recorded intent; charging lands with payments).
- `RatingCubit`: startRating, star setters (1-5 validated), tag toggling inside the catalog only, tip tap-again-to-clear, submit gated on food (+ courier when present), emits `OrderRated` for the host.
- Screen r13: تخطي, restaurant question, order summary line, star rows, FilterChips, note field, courier section (م محمد سامي وصّل طلبك في ٢٧ دقيقة), tip ChoiceChips incl. مبلغ آخر placeholder, إرسال التقييم disabled until complete. Arabic RTL, pure UI, material_ui.
- `RatingConfig` from day one (courier_tip enabled|disabled); module.yaml declares it; harness mounts it + a composition test drives startRating -> submit -> OrderRated on the shared bus.
- Backend rejects a second rating for the same order with 409 ALREADY_RATED; fake mirrors it.
- 219 Flutter tests green total (rating +11), backend 95 green, analyzer clean everywhere.

Backend counterpart in app-builder-backend (same batch): `ratings` module, JWT + ownership-guarded.

## 2026-11-26 12:35 - Deployed live: backend on SnapDeploy, web demo on Netlify

- **Backend live:** https://app-builder-backend-8b270.containers.snapdeploy.app
  (container `app-builder-backend-8b270`, deployment 62aa0bd8). Verified from
  outside: `GET /api/v1/health` 200, register 201 + login 200 against Neon.
  Auto-deploy-on-push is ON: every push to `main` redeploys. First build
  failed (sandboxed builder cannot untar - see 12:00 entry); the
  official-maven-image Dockerfile built clean.
- **Web demo live:** https://app-builder-demo.netlify.app - moved off GitHub
  Pages because the repo is private (Pages needs a public repo on the free
  plan). `netlify.toml` builds the Flutter web demo from source on every
  push to main with `--dart-define API_BASE_URL=<backend URL>`; the site is
  public. `.github/workflows/deploy-web.yml` is removed - superseded.
- **CORS:** `ALLOWED_ORIGINS` on SnapDeploy now carries the Netlify origin,
  the old github.io origin and localhost:8080 (exact-origin matching, no
  patterns). Env edits there apply by zero-downtime rolling restart and do
  not consume deploy quota.
- Free-tier reality stands: the backend sleeps after ~15 min idle and a
  browser visit wakes it in ~60-90s. Always-On is $12/mo on SnapDeploy;
  ClawCloud Run remains the alternative if its DNS recovers.

## 2026-11-26 13:10 - Batch 12: addresses feature (design ro1)

Eleventh feature module, first of the restaurant optional set (SCREEN_MAP
اختيارية): العناوين المحفوظة.

- `features/addresses` (Clean Architecture, rule 1): domain `SavedAddress`
  entity + `AddressesRepository` contract + `AddressesException`; data
  `AddressDto` (camelCase, server owns id/isDefault),
  `FakeAddressesRepository` (mirrors the server default rules),
  `SpringBootAddressesRepository` (ApiClient, `/api/v1/addresses/{userId}`);
  presentation `AddressesCubit` (loadFor / add / edit / remove /
  makeDefault, configured cap check with an Arabic message) + ro1 screen:
  RTL cards with label, الافتراضي badge, تعديل/حذف with confirm dialog,
  "+ إضافة عنوان جديد" with a validated label+details dialog.
- Rule 9 from day one: `AddressesConfig` (`max_addresses`: 5 / 10 /
  unlimited, default unlimited) + module.yaml `configuration` block;
  `provides: saved_addresses`, compatible_with all ten shipped features.
- Composition (rule 11): the feature imports no other feature;
  `DefaultAddressChanged` on the bus carries default switches for a future
  checkout wiring (also emitted for the first-address auto-default and the
  delete-promotion).
- Host wiring: app/pubspec dep, instantiation next to the other features,
  `loadFor` on `UserSignedIn`, composition test (add → default → bus event)
  + automatic module.yaml conformance coverage.

Tests: 236 total Flutter tests green (16 feature: config parsing, dto,
cubit default rules incl. cap and delete-promotion, four widget flows;
+1 harness composition test). `flutter analyze` clean on feature + app.
Backend: 111 tests green (see app-builder-backend PROGRESS).

Self-review notes: cap check happens before submit so a full list never
calls the server; delete-promotion event only fires when the deleted card
was the default; the spring repo maps 404 to Arabic not_found; the dialog
save stays disabled until both fields are non-blank.

## 2026-11-26 13:35 - Batch 13: coupons feature (design ro2)

Twelfth feature module: الكوبونات والعروض.

- `features/coupons` (Clean Architecture, rule 1): domain `Coupon` +
  `CouponProgress` entities + `CouponsRepository` contract (+`CouponWallet`)
  + `CouponsException`; data `CouponDto`/`CouponWalletDto` (camelCase,
  server owns state), `FakeCouponsRepository` (mirrors the design catalog
  and one-shot-use rule), `SpringBootCouponsRepository`
  (`/api/v1/coupons/{userId}`, 404/409/410 mapped to Arabic messages);
  presentation `CouponsCubit` (loadFor / use) + ro2 screen: RTL coupon
  cards with code panel + استخدام, صالحة للاستخدام (٣) and منتهية sections
  (faded, no button), and the "قريب من كوبون جديد!" card with a progress
  bar. Counters render in Arabic-Indic digits like the design.
- Rule 9 from day one: `CouponsConfig` (`progress_visible`: yes/no,
  default yes) + module.yaml `configuration` block;
  `provides: coupon_wallet`, compatible_with all eleven shipped features.
- Composition (rule 11): `CouponUsed` on the bus when the server confirms
  a use — checkout can listen without any import.
- Host wiring: app/pubspec dep, instantiation, `loadFor` on `UserSignedIn`,
  composition test (use → CouponUsed on the bus) + automatic module.yaml
  conformance coverage.

Tests: 261 total Flutter tests green (14 feature: config parsing, dto +
wallet dto, cubit wallet/use/refusals, three widget flows; +11 harness:
composition test + conformance). `flutter analyze` clean on feature + app.
Backend: 123 tests green (see app-builder-backend PROGRESS).

Self-review notes: the expired list keeps catalog order (server contract,
pinned by a MockMvc test); استخدام is one-shot and the failure path keeps
the list intact; the progress bar fraction is zero-safe when the backend
sends no progress block.

## 2026-11-26 14:05 - Batch 14: loyalty feature (design ro3)

Thirteenth feature module: نقاط الولاء.

- `features/loyalty` (Clean Architecture, rule 1): domain `LoyaltyAccount`
  (tier progress computed), `LoyaltyReward`, `LoyaltyHistoryEntry` +
  `LoyaltyRepository` contract (+`LoyaltyOverview`) + `LoyaltyException`;
  data `LoyaltyOverviewDto` (camelCase, Instant timestamps),
  `FakeLoyaltyRepository` (seeds the design wallet: ٧٢٠ نقطة ذهبية),
  `SpringBootLoyaltyRepository` (`/api/v1/loyalty/{userId}`); presentation
  `LoyaltyCubit` (loadFor / redeem) + ro3 screen: RTL hero card (balance,
  نقطة متاحة, tier chip), next-tier progress card with bar and perks,
  استبدل نقاطك rows (locked rows مقفلة, confirm dialog before redeem),
  آخر الحركات with green +/red - Arabic-Indic amounts.
- Rule 9 from day one: `LoyaltyConfig` (`redeem_enabled`: yes/no, default
  yes) + module.yaml `configuration` block; `provides: loyalty_points`,
  compatible_with all twelve shipped features.
- Composition (rule 11): `LoyaltyRewardRedeemed` on the bus when the
  server confirms — checkout can listen without any import.
- Host wiring: app/pubspec dep, instantiation, `loadFor` on `UserSignedIn`,
  composition test (redeem → LoyaltyRewardRedeemed) + automatic
  module.yaml conformance coverage.

Tests: 285 total Flutter tests green (13 feature: config, dto top-tier +
design numbers, cubit load/redeem/refusals, four widget flows; +11
harness). `flutter analyze` clean on feature + app. Backend: 135 green.

Self-review notes: redeeming deducts spendable points but never lifetime,
so tiers only move up; the confirm dialog closes before the async redeem
finishes and the failure path leaves the balance untouched; locked rows
have no tap target at all (not just a refusal).

## Batch 15 — support chat (design restaurant/ro4) — 2026-11-26

**Feature:** `features/support` — conversation with the restaurant's support agent.
- Entities: `SupportMessage` (sender user/agent, body, timestamp); repository
  contract returns oldest-first conversations; `send` returns the stored user
  bubble plus the server's canned agent reply in one outcome.
- `FakeSupportRepository` seeds the design's exact transcript (سارة من الدعم,
  الطلب #١٠٤٣) and mirrors the backend's keyword replies.
- `SpringBootSupportRepository` on `/api/v1/support/{userId}/messages`
  (camelCase DTOs, sender USER/AGENT).
- Screen ro4: agent header with presence line, day chip اليوم, in/out bubbles
  with Arabic-Indic timestamps (١٠:١٥ م) and ✓✓ on user bubbles, quick-reply
  chips (وين طلبي؟ / مشكلة في الدفع / تعديل الطلب / إلغاء), composer with
  send-on-submit.
- Config from day one (rule 9): `quick_replies_enabled` (yes/no) in
  `SupportConfig` + module.yaml (`provides: support_chat`).
- Composition (rule 11): `SupportMessageSent` on the bus after server
  confirmation; the feature imports nothing from other features.
- Harness: MountedFeature entry + composition test (send emits the bus event).
- Tests: 15 feature (4 dto + 3 config + 4 cubit + 4 screen) + 12 harness
  composition; 144 app tests total; analyzer clean on feature + app.

**Backend:** new `support` module — see app-builder-backend PROGRESS.md.

Last restaurant design (ro4); the SCREEN_MAP restaurant set is complete.

## Batch 16 — store catalog (designs store/s1-s4) — 2026-11-26

**Feature:** `features/store_catalog` — the store template's catalog (demo
store ستايل هب).
- Entities: `StoreCategory` (6 departments with design counts),
  `StoreProduct` (price, strikethrough old price, discountPercent badge,
  rating, counts, sizes, colors), `StoreHome` bundle; `StoreSort` enum
  (best_selling / price_desc / newest) with the backend's wire values.
- `FakeStoreCatalogRepository` seeds the designs' exact 9 products and
  mirrors the backend's flash (top 2 discounted by sales) and sort rules;
  `SpringBootStoreCatalogRepository` on `/api/v1/store/...` (camelCase DTOs).
- One `StoreCatalogCubit` carries home + open listing + open detail.
- Screens (Arabic-first RTL, rule 12): s1 home (store header + bell,
  search bar, season-offer banner, category chips, عروض الفلاش with
  countdown chips, وصل حديثًا grid), s2 categories directory, s3 listing
  with sort chips and filters affordance, s4 product detail (EU size chips,
  color chips, quantity stepper, أضف للسلة with live total). The template's
  bottom nav belongs to the host shell, not this feature.
- Composition (rule 11): `StoreProductAddedToCart` on the bus from the
  detail screen; the catalog never imports cart.
- Config from day one (rule 9): `flash_sale_enabled` (yes/no) in
  `StoreCatalogConfig` + module.yaml (`provides: store_catalog`).
- Tests: 13 feature (3 dto + 2 config + 5 cubit + 3 screen) + harness
  composition test; 155 app tests total; analyzer clean on feature + app.
- Test-debug note: `Future.delayed` fakes must be awaited via
  `tester.runAsync` inside testWidgets (FakeAsync never fires them), and
  the card's price row is one ellipsizing Text.rich so narrow flash cards
  never overflow.

**Backend:** new `store` module — see app-builder-backend PROGRESS.md.

## Batch 17 — store search + store cart & checkout (designs s5-s7) — 2026-11-26

**store_catalog gains s5 search:** `search(query, sort)` +
`searchTrends()` on the repository (fake mirrors the backend's name/brand
match and sorts), `StoreCatalogCubit.openSearch/search`, and the
`StoreSearchScreen` (field, sort chips, ترند دلوقتي chips, نتائج مقترحة
rows). 17 feature tests.

**New feature: `features/store_cart`** (designs s6 cart / s7 checkout).
- Entities: `StoreCartEntry` (size — color line), `ShippingMethod`
  (aramex ٤٥ / Bosta ٦٥ / pickup مجانًا, with the backend's wire values),
  `StoreCartView` summary bundle, `StoreCheckoutResult`.
- `FakeStoreCartRepository` seeds the design's 3 lines (٥٬٠٩٨ subtotal,
  ١٬٠٠١ season discount from old prices, ٩٠٣ left for free shipping) and
  resolves add() prices from a demo catalog, never the client;
  `SpringBootStoreCartRepository` on `/api/v1/store-cart/{userId}` (PUT
  for the stepper, ApiClient has no PATCH).
- `StoreCartCubit`: loadFor, addProduct (the host's entry point for
  StoreProductAddedToCart), stepper/zero-removes, clear (تفريغ),
  selectShipping re-pricing, confirmOrder → `StoreOrderPlaced` on the bus
  (rule 11 — never imports catalog or orders).
- Screens (Arabic-first RTL, rule 12): s6 with the free-shipping progress
  bar and summary, s7 with address/shipping/payment cards, items recap
  and تأكيد الطلب → confirmation. A real bug the tests caught: the
  empty-cart branch shadowed the confirmation view after checkout.
- Config (rule 9): `free_shipping_threshold` in `StoreCartConfig` +
  module.yaml (`provides: store_cart`).
- Host wiring in main.dart maps `StoreProductAddedToCart` onto the cart's
  addProduct; the composition test proves catalog → cart → order-placed
  end to end. 14 feature tests; 166 app tests; analyzer clean everywhere.

**Backend:** store search endpoints + new `storecart` module — see
app-builder-backend PROGRESS.md.

## Batch 18 — store addresses (s8) + store payment (s9) — 2026-11-26

**addresses feature extended for s8:** `SavedAddress` gains optional
`phone` and `note` (the design's "موبايل: …" and courier notes like
"الاستقبال يستلم نيابة عني"); DTO round-trips both, the fake threads them,
the list screen shows them, and cubit add/edit accept them. The shared
feature stays backward compatible (16 tests green).

**New feature: `features/store_payment`** (design s9).
- Entities: `StorePaymentMethod` (masked card / e-wallet only — never a
  full PAN) and `InstallmentPlan` (٣/٦/١٢ شهر).
- `FakeStorePaymentRepository` seeds the design's فيزا ٤٢١٠ + فودافون كاش
  and mirrors the backend's installment rates (٢٫٢٥٪ / ٥٫٢٥٪ / ١٠٫٥٪);
  `SpringBootStorePaymentRepository` on `/api/v1/payments/...`.
- `StorePaymentCubit`: loadFor(userId, total), select(choice) lazy-pricing
  the تقسيط plans, selectInstallment, pay → `StorePaymentCompleted` on the
  bus (rule 11 — never imports checkout or orders).
- Screen (Arabic-first RTL, rule 12): total header, method radios, COD,
  wallet, تقسيط with the design's chips (١٬٤٦٣ / ٧٥٣ / ٣٩٥ on ٤٬٢٩٢), the
  ادفع button and the encryption line; completion view.
- Config (rule 9): `installments_enabled` in `StorePaymentConfig` +
  module.yaml (`provides: store_payment`).
- Hosts call `loadFor(userId, total: cartTotal)` when opening payment
  (the total only exists at checkout time, so main.dart mounts without
  auto-loading). 9 feature tests; 177 app tests; analyzer clean.

**Backend:** addresses phone/note + new `payments` module — see
app-builder-backend PROGRESS.md.

## Batch 19 (2026-11-26) — store orders (s11/s12) + store reviews (s13)

**Flutter:** new `store_orders` feature (design store/s11 list +
store/s12 tracking) + s13 reviews inside `store_catalog`.
- `store_orders`: طلباتي screen with tabs (الكل / قيد التوصيل / اتسلمت /
  ملغية), order cards with Arabic status badges, and the tracking screen
  (courier + tracking number, 5-step timeline, product lines, totals).
  Config (rule 9): `show_canceled_tab`. Opening a timeline emits
  StoreOrderTrackingViewed; no cross-feature imports (rule 11).
- `store_catalog`: StoreReviewsCubit + التقييمات screen — overview
  (average/stars/count/distribution bars), tabs (الأحدث / الأعلى تقييم /
  بالصور) + مقاس chip, review cards, اكتب تقييمك →
  StoreReviewWriteRequested. Config: `reviews_enabled` mounts the
  `/store-reviews` route.
- Fake repositories mirror the backend demo seeds exactly; Spring Boot
  repositories wired to `/api/v1/store-orders/**` and
  `/api/v1/store/products/{id}/reviews**`.
- 11 store_orders tests; store_catalog 17 → 23; harness 177 → 189
  (mount contract + new store orders composition group). Analyzer clean.

**Backend:** `storeorders` module + reviews in `store` — see
app-builder-backend PROGRESS.md.

## Batch 20 (2026-11-26) — served OpenAPI/Swagger UI + store favorites (so1)

**Flutter:** new `store_favorites` feature (design store/so1).
- المفضلة grid: 2-column product cards (name/brand/price) with the
  count line (٦ منتجات), heart-to-remove, card tap →
  StoreFavoriteProductOpened. Config (rule 9): grid_columns.
- Spring repository composes the generic favorites endpoints with the
  store product endpoint over the wire — never a feature import
  (rule 11); a favorite whose product left the catalog is skipped.
- 8 feature tests; harness 189 → 200 (mount contract + store favorites
  composition group). Analyzer clean.

**Backend:** springdoc (served OpenAPI spec + Swagger UI) — see
app-builder-backend PROGRESS.md, batch 20.

## Batch 21 (2026-11-26) — store coupons (so2) + store support (so3)

**Flutter:** new `store_coupons` and `store_support` features (designs
store/so2, store/so3).
- `store_coupons`: الكوبونات wallet — متاحة ليك cards (code chip,
  title/terms/validity, استخدام) + اتستخدمتها قبل كده history with
  مستخدم/منتهي chips. Using a coupon moves its card to history and
  emits StoreCouponUsed (rule 11). Config (rule 9): history_enabled.
- `store_support`: الدعم الفني chat with ريهام — فريق الدعم (presence
  line متاحة الآن — بترد في دقايق), النهاردة chip, the SH-2841 design
  transcript, quick-reply chips (تتبع طلبي / إرجاع منتج / مشكلة في
  الدفع / تغيير العنوان), composer. Sends emit StoreSupportMessageSent.
  Config (rule 9): quick_replies_enabled.
- Both reuse the generic platform backends over the wire (store-coupons
  gets the design wallet from the backend STORE_CATALOG; store support
  reuses /api/v1/support/**) — never a feature import.
- 8 store_coupons + 11 store_support tests; harness 200 → 222 (mount
  contracts + store coupons/store support composition groups).
  Analyzer clean everywhere.

**Backend:** `coupons` module store wallet (Coupon.STORE_CATALOG,
StoreCouponsController) — see app-builder-backend PROGRESS.md.

## Batch 22 (2026-11-26) — booking catalog (b1-b3): the bookings template begins

**Flutter:** new `booking_catalog` feature (designs bookings/b1-b3).
- b1 الرئيسية: greeting (صباح الخير يا يوسف), search, promo banner
  (خصم ٢٥٪ على أول حجز — mount-time `promo_enabled`, rule 9), التخصصات
  chips, أخصائيين مميزين cards, قريب منك venues, bottom nav.
- b2 تفاصيل الخدمة: title/stats, اختار الباقة selectable package cards
  (design preselects حلاقة + ذقن), يبدأ من footer + اختار الموعد →
  BookingSlotSelectionRequested.
- b3 ملف الأخصائي: stats row (التقييم/خبرة/حجز/التزام), خدماته, آخر
  التقييمات, احجز مع كريم → BookingWithSpecialistRequested.
- Open events for service/specialist/venue (BookingServiceOpened,
  BookingSpecialistOpened, BookingVenueOpened); no cross-feature
  imports (rule 11). Spring repository against
  /api/v1/booking-catalog/**; fake mirrors the design seeds.
- 14 feature tests; harness 222 → 233 (mount contract + booking catalog
  composition group). Analyzer clean.

**Backend:** `bookingcatalog` module — see app-builder-backend
PROGRESS.md.

## Batch 23 (2026-11-26) — booking flow (b4-b6)

**Flutter:** new `booking_flow` feature (designs bookings/b4-b6).
- b4 اختار اليوم: نوفمبر ٢٠٢٦ month grid (past days dimmed, ٢٦-٢٩ open,
  ٣٠ closed), اليوم المختار card (٦ فترات / أقرب موعد تاني السبت ٢٨),
  closed-day note, CTA اختار الفترة — الجمعة ٢٧ نوفمبر.
- b5 اختار الموعد: day strip, الصبح / بليل sections, محجوز slots
  disabled, summary card, CTA تأكيد الموعد.
- b6 تأكيد الحجز: details card, ادفع عربون ٣٠ ج / ادفع كامل ١٢٠ ج
  (config `deposit_option_enabled`, rule 9), cancellation note, totals,
  ادفع العربون وأكد → success pane. Client shows the ٢٥٪ preview; the
  server owns the authoritative math.
- Events: BookingFlowStarted, BookingSlotConfirmed, BookingConfirmed.
  The flow never imports booking_catalog (rule 11): the host maps
  BookingSlotSelectionRequested to `startFlow` (app/main.dart +
  composition test).
- Spring repository against /api/v1/bookings/**; fake mirrors the
  seeded days. 14 feature tests; harness 233 → 244. Analyzer clean.

**Backend:** `bookings` module — see app-builder-backend PROGRESS.md.

## Batch 24 (2026-11-26) — my bookings (b7-b8)

**Flutter:** new `my_bookings` feature (designs bookings/b7-b8).
- b7 حجوزاتي: قادمة / سابقة / ملغية tabs, booking cards with status
  chip, إعادة جدولة / إلغاء on upcoming, احجز تاني on past/canceled.
- b8 تفاصيل الحجز: countdown, رقم الحجز, العربون المدفوع / الباقي,
  العنوان, إعادة جدولة, إلغاء الحجز, free-cancellation note.
- Config `cancel_enabled` (rule 9). Events: MyBookingOpened,
  MyBookingCanceled, MyBookingRescheduleRequested,
  MyBookingRebookRequested. The host refreshes the list on
  BookingConfirmed (app/main.dart); no cross-feature imports (rule 11).
- Spring repository against /api/v1/bookings/**; fake mirrors the four
  design bookings. 11 feature tests; harness 244 → 255. Analyzer clean.
- Not yet: b9 reminders, b10 rating, b11 search, bo1 map, bo2 chat.

**Backend:** `bookings` module extended — see app-builder-backend
PROGRESS.md.

## Batch 25 - booking_reminders (b9) + booking_rating (b10)

- `booking_reminders`: تذكيرات المواعيد with the three server-owned
  cards (قبل بيوم, قبل بساعتين, وقت التحرك), switches saved via PUT,
  حجوزاتك الجاية with the enabled-count label. Config
  `travel_alert_enabled`. Event: BookingRemindersChanged. The host feeds
  the upcoming list from the new `MyBookingsLoaded` event (rule 11).
- `booking_rating`: star rating (default 5), five criteria chips,
  optional comment, tip choices ١٠/٢٠/٣٠/لأ, إرسال التقييم, تخطي دلوقتي.
  Config `tips_enabled`. Events: BookingReviewSubmitted,
  BookingReviewSkipped. Entry point `startReview`. Tip is recorded only,
  no real charge.
- my_bookings now emits MyBookingsLoaded. Harness 255 → 276, analyzer
  clean.
- Not yet: b11 search, bo1 map, bo2 chat.

**Backend:** `bookingreminders` and `bookingreviews` modules, see
app-builder-backend PROGRESS.md.

## Batch 26 - booking_search (b11) + booking_branches (bo1) + booking_chat (bo2)

- `booking_search`: البحث with query, "N نتايج قريبة منك", the four sort
  chips (الأقرب / الأعلى تقييم / الأرخص / مفتوح دلوقتي) and the venue
  cards. Config `search_sort_enabled`. Event: BookingSearchVenueSelected.
  Entry point `searchFor`.
- `booking_branches`: الفروع على الخريطة with numbered pins (pure-UI canvas),
  the selected branch card, احجز في الفرع ده and الاتجاهات. Config
  `directions_enabled`. Events: BookingBranchBookRequested,
  BookingBranchDirectionsRequested (the host owns the booking flow and the
  maps launcher, rule 11). A real map widget is a host concern.
- `booking_chat`: استفسار thread with the venue, quick-reply chips,
  input. Config `quick_replies_enabled`. Event: BookingChatMessageSent.
  Entry point `loadFor`.
- Harness 276 → 307, analyzer clean. Booking scenario (b1-b11, bo1, bo2)
  is now complete.
- Not yet: wallet (22), تعليم (23), admin (15).

**Backend:** `bookingsearch`, `bookingbranches`, `bookingchat` modules, see
app-builder-backend PROGRESS.md.

## Polish batch - design fidelity (26 Nov 2026)

Cause: screens were built from text descriptions, not from the design PNGs.
Fixed under README rules 14-17 (PNG is the source of truth, no "demo"
branding, product quality bar, new screens designed by us).

- core: new `Midnight` design kit (`midnight.dart`): scaffold with glows,
  glass cards, gradient buttons, fields, segmented control, app bar, brand
  mark; tints `platform` (teal to violet), `sky` (bookings), `amber`.
  Noto Sans Arabic bundled in the host.
- auth: login and signup rebuilt to design/platform/07-login and
  06-signup (Arabic, centered glass card, social buttons, trust notes);
  confirm-password removed, as in the design.
- host: home rebuilt to 09-myapps (nav, stats, app cards, activity); the
  composed feature list moved to its own `/components` page; all "Demo"
  text removed, app title is بَنّاء.
- booking_catalog b1-b3 and booking_flow b4-b6 rebuilt with the sky tint
  against design/bookings PNGs. Old teal 0F766E removed from these screens.
- `app/test/shots` renders screens to PNG for side-by-side comparison
  (`SHOTS=1 flutter test test/shots`).
- Known design note: b4 draws November 2026 starting one weekday late
  (1 Nov 2026 is a Sunday); the code keeps the correct calendar.
- Not yet reworked to PNG: b7-b11, bo1, bo2 and the store/restaurant
  feature screens; they follow in the next polish batches.

## Polish pass 2 (Midnight sky, matched to design PNGs)
- my_bookings b7/b8, booking_reminders b9, booking_rating b10, booking_search b11, booking_branches bo1, booking_chat bo2 rebuilt on the Midnight kit (sky tint).
- Render harness extended (app/test/shots); every screen checked side by side with its PNG.
- Known: the star glyph in the search subtitle needs a fallback font in the test renderer only; the web build falls back automatically.
- store_catalog s1 home + product card rebuilt on Midnight violet tint (MidnightTint.violet). Next: s2-s5, s6-s13 store screens, then restaurant/wallet/admin.
- store_catalog s2 categories + s3 listing rebuilt (violet). Remaining store: s4 product, s5 search, s6-s13 cart/checkout/addresses/payment/confirm/orders/tracking/reviews, so1-so3.
- store_catalog s4 product + s5 search rebuilt (violet); fixed raw category id shown on product page. Remaining store: s6-s13, so1-so3.
- store_cart s6 cart + s7 checkout rebuilt (violet); checkout recap rows now show line totals as in the design. Sample season discount (1001 vs design 851) comes from fake catalog old prices, not UI.
- store_payment s9 rebuilt (violet), method order matches design, Arabic digits. Pending store: s8 addresses (shared addresses feature, needs tint config), s10 confirm, s11-s13, so1-so3.
- store_orders s11 orders, s12 tracking rebuilt on violet Midnight; new StoreOrderConfirmedScreen (s10, host-wired). Pending: s8, s13, so1-so3.
- store_catalog s13 reviews, store_favorites so1, store_coupons so2 (+headline field), store_support so3 rebuilt on violet Midnight. Known: backend newest-review order is id-desc (sr-3 first) vs design order.
- addresses: s8 (violet, عناوين الشحن) and ro1 (amber) via tint/title params; store polish complete.
- restaurant catalog r2 menu + r3 dish on amber Midnight (menu has optional cartBar/onSearch host hooks). Pending restaurant: r1 home, r4 search, r7 map, r8 payment (no feature code yet), cart r5, checkout r6, confirm r9, tracking r10, detail r11, orders r12, rating r13, favorites r14, ro2-ro4.
- 2026-11-26 restaurant r5 cart + orders r6/r9-r12 rebuilt on Midnight amber (Arabic digits, tests green, analyze clean).
- restaurant favorites r14 + rating r13 rebuilt on Midnight amber.
- restaurant coupons ro2 on Midnight amber.
- restaurant loyalty ro3 + support ro4 on Midnight amber; shots ro2-ro4, r13, r14.
- 'demo' wording removed from Flutter repo code/comments/identifiers (package banna_app, BannaApp, sample* ids, guest-user). Remaining on purpose: README rule line + the deployed Netlify URL. All 29 packages tests green; app composition 307 tests green.

## 2026-11-27 hardening + APK pipeline
- Previews fixed (API base `/api/v1/`), session persistence, per-user apps, template-scoped picker (da4b13c, pushed).
- APK pipeline: `.github/workflows/build-apk.yml` (workflow_dispatch: build_id, app_id, app_name, template, features, api_base_url), `tools/gen_app.sh` (package id + label), `app/lib/build_config.dart` (BANNA_* dart-defines; generated app shows only enabled features). Release tag `apk-<build_id>`, debug signing in v1.

## theme_mode feature
Optional feature `features/theme_mode` (light / dark / system, persisted).
Emits `ThemeModeChanged`; the host maps it to `MidnightThemeConfig.light`.
Host: restaurant id now comes from `BuildConfig.restaurantId`.
Tests: 4 in the package, 310 in the app. Not yet verified on a device.

## ARCHITECTURE.md and ci.yml
ARCHITECTURE.md documents the feature contract with a worked example and
the recorded delivery, publishing, upgrade and CI decisions. `ci.yml`:
rule 11 check plus a negative fixture that must fail, per-package
analyze and test with path filters, nightly full matrix, Flutter pinned.
First ci.yml run failed (empty package matrix when only docs changed); fixed, awaiting re-run.

## 2026-11-27 APK pipeline review (not yet run)
- build-apk.yml has NEVER run. Nothing triggers it yet: the backend must call workflow_dispatch with a token that has workflow scope, then poll the run and read the release `apk-<build_id>`.
- Fixed: inputs reached the shell by `${{ }}` interpolation (an app name with quotes or `$( )` could inject commands). They now pass through env vars. Template input text said "booking" but the app id is "bookings"; corrected.
- Still open: debug signing only (no per-app key, not installable from a store), Android namespace is still com.example.demo_app, first real run may fail on the Flutter/Gradle environment, release is created in this private repo (download needs a token), per-app icon not generated.

- 27 Nov: content standard slice 1 (store catalog icons/images from iconKey/imageUrl; cart, favorites, orders and restaurant dishes still to do).
- 27 Nov: content standard slice 2 (cart, favorites, order lines, restaurant dishes). Remaining hardcoded: booking_search/booking_home icons by category name.
- 27 Nov: content standard slice 3 (booking specialties, specialists, search venues). All hardcoded name/id icon inference in generated-app screens is now removed; next: admin dashboard package.
- 27 Nov: admin dashboard package built against contract draft v1 (not wired into app; backend endpoints not live).
- 27 Nov: docs/feature-dependencies.json + generated .md + tools/check_dependencies.py (wired into check_rules.sh). All requirements approved by Youssef 27 Nov (basis product_rule), enforced by the server and auto-added by the wizard.
- 27 Nov: docs review: README (layout, live host, rules 26-30), PROJECT_CONTEXT refreshed, TESTS summary, new docs/vision.md, flows.md, pitfalls.md.
- 27 Nov (owner feedback, 18:40): planned fixes. (1) venue detail + booking from a venue card, backend-driven, no hardcoded ids. (2) booking search as you type. (3) separate the previewed app's session from the platform session: preview sign-out only leaves the preview now; later per-app end-user auth (appId-scoped accounts, a second client and token in the host) once the backend per-app migration lands. (4) wizard hint when a feature is switched on without its requirements, not only at Next. (5) docs/feature-depth.md is the depth map to work through feature by feature.
- 27 Nov (19:00): LOCAL, unverified live. (a) booking_search searches as you type (350 ms debounce, stale replies ignored, stable controller). (b) preview sign-out closes the preview and returns to app details, no platform UserSignedOut. (c) profile screen and edit form redesigned in the Midnight style, retry on error, avatar only from avatarUrl, empty phone/bio show an "add" hint, no stats (no endpoint, and Rule 11 forbids reading other features). (d) venue detail screen (`booking_venue_screen.dart`, repository `venueDetail`, DTO `BookingVenueDto`): optional area/rating/description shown only when present, 0 services and 0 specialists show empty states, 404 gives an Arabic message plus retry. The hardcoded `bvn-elegance` check is gone from the home screen. Needs the backend endpoint live, then a phone check.
| 27 Nov | LOCAL, unverified live: بَنّاء web wired to backend apps/builds | app/lib/apps_api.dart (HttpAppsApi: list/create/update/delete, startBuild, build status, downloadApk with the Bearer header), core getJsonAny/getBytes, save_file (web blob download). Wizard creates the app on the server and uses the returned id; the app page shows the real build status (QUEUED..SUCCESS/FAILURE/TIMED_OUT), polled every 10 s; تحميل APK appears only on SUCCESS; old device-only apps upload once and are then removed locally; the static notice, timer-based fake progress and stale FAQ lines are gone. Tests: app 327 (apps_server_test: create, failed create, build lifecycle, failed build, rename/delete, upload-local, failed upload keeps the copy), core 27, analyze clean. Needs live check: wizard POST 200, build to SUCCESS on real GitHub Actions, APK download |
| 27 Nov | LOCAL, unverified live: APK download via signed link | The client no longer proxies the APK through the backend (it crashed the container). On click it asks GET .../builds/{id}/download-link (fresh each click, never cached) and hands the signed https URL to the browser by navigation (anchor, no fetch: the file host has no CORS). Progress: honest indeterminate state «جاري تجهيز التحميل» while the link is fetched, then the browser shows its own download bar; a toast says so. A real percentage bar is not possible without CORS on the file host. core getBytes removed. Tests: app 327 (fresh link per click), core 27, analyze clean. Needs live check after publish |
| 27 Nov | LOCAL, unverified live: no double upload of device apps | Reproduced in a test: two pages loading at once uploaded each device app twice (live account showed ttffft, jdhdi, دد twice). Fix: each device app is claimed in-process before the POST, storage is re-read right before sending, and a claimed app is left alone by the second run until the first removes it. Tests: app 328 (new: two stores bound at once upload once), core 27, analyze clean. Server-side dedupe not done: needs a backend change (name+settings hash), asked via parent |
| 28 Nov | LOCAL, unverified live: build progress, Arabic API errors, stale-version guard | (1) BuildProgressView: Arabic step label, step x of y, elapsed, bar marked as an estimate; indeterminate and number-free when the backend sends no progress; polling 4 s. (2) friendlyApiMessage maps DOWNLOAD_MOVED, BUILD_NOT_READY, BUILD_ALREADY_RUNNING, APP_NOT_FOUND and 401/403/404/409/410/429/5xx to Arabic; raw English backend text is never shown. (3) VersionGuard: bundle carries APP_VERSION (git sha), tools/build_web.sh writes version.txt beside it, the page reads it every 3 min with no-store and shows a reload banner when it differs. Build script refuses a host with /api/v1 (cause of the doubled-path incident). Tests: app 336, core 27, analyze clean. Needs live check after publish and a real build for the progress view |
| 28 Nov | LOCAL, unverified on a device: Android release manifest INTERNET permission | Found after the owner installed the APK of «متجري»: sign-in said «تعذر الاتصال بالسيرفر». Cause: app/android/app/src/main/AndroidManifest.xml had no INTERNET permission (only the debug and profile manifests do), so a release APK has no network at all. Fixed and guarded by a test. Needs a rebuilt APK installed on a phone to confirm. Related open issue: the sign-in screen of a generated app still says «جديد على بَنّاء؟» (platform wording) |
| 28 Nov | LOCAL, unverified on a device: generated-app auth screens use the app name, API base normalised | (1) AuthConfig.appName (null on the platform): login and register screens of a generated app show its own name with no platform tagline, no «جديد على بَنّاء؟», no «مجانًا»/«بدون بطاقة ائتمان»/«أول تطبيق خلال دقائق»/«وبدء البناء» promises; core PlatformBrand takes an optional name. (2) apiBaseWithVersion: the base URL is always https://host/api/v1/ whether the build got the host or the host with /api/v1 (the APK pipeline sends /api/v1; main.dart added it again, which would have broken every relative path). Tests: app 339, core 27, auth 27, analyze clean. Not verified on an Android device |
| 28 Nov | LOCAL, unverified live: fixes from the متجري web journey | (1) store payment screen spun forever on a direct open: the host never called loadFor for it (initial state is loading). The store group now loads methods with total 0; with no order total the screen shows «—» and a disabled «ادفع» instead of a spinner. (2) store product cart icon was a dead decoration: StoreCatalogFeature takes a host-supplied cartRoute (rule 11, no import), the icon opens it, and it is hidden when null; main.dart passes StoreCartFeature.homeRoute. (3) BuildProgressView shows only «اكتمل البناء» when phase is DONE (the backend elapsed/estimate are wrong for finished builds until its fix ships). (4) Google/Apple buttons are hidden in generated apps (socialLogin: !BuildConfig.isGenerated); they stay on the platform where the screen explains they are not available yet. Tests: app 340, store_catalog 28, store_payment 10, analyze clean. Needs live check after publish |
| 28 Nov | LOCAL, unverified live: store favorites from the catalog, orders refresh, honest cart | (1) The heart on store product cards and the product screen is now real: StoreCatalogCubit.toggleFavorite flips it at once and emits StoreFavoriteToggleRequested; the host calls StoreFavoritesCubit.add (POST favorites/{uid}) or remove and pushes the real hearted ids back with setFavoriteIds (a refused add reverts the heart). The favorites repository gained add(). (2) Store favorites opened without a signed-in user says «سجّل دخولك عشان تشوف مفضلتك» instead of spinning. (3) A placed store order reloads «طلباتي» (host listener on StoreOrderPlaced). (4) The cart promo-code row is hidden: it had no input and no server call; applying a coupon returns with the backend endpoint (POST store-cart/{uid}/coupon). Tests: app 341, store_catalog 29, store_favorites 9, store_cart 16, analyze clean. Needs live check after publish |
| 28 Nov | LOCAL: T-FE1 core connector (no behaviour change) | The core wiring of main.dart (bearer stamp on sign-in/out, session-expired sign-out, profile forwarding, profile sign-out inside previews, settings -> theme/locale, theme_mode) moved to app/lib/connectors/core_connector.dart; widget-state parts are callbacks. Tests: app 345 (+4 core_connector_test: bearer stamped/cleared, settings callback, no-feature safety, 401 hook), analyze clean, check_rules OK |
| 28 Nov | LOCAL: T-FE2 store connector (no behaviour change) | Store wiring of main.dart moved to app/lib/connectors/store_connector.dart: favorite-toggle <-> favorites/catalog, StoreProductAddedToCart -> cart, StoreOrderPlaced -> orders reload, store group loadFor (payment total 0), catalog ensure-loaded. `requires` lists the 7 store feature ids; absent partners are ignored. Tests: app 350 (+5 store_connector_test), analyze clean, check_rules OK |
| 28 Nov | LOCAL: T-FE4 configurable auth base path | SpringBootAuthRepository takes basePath (default /api/v1/auth) and has .forApp(appId) -> /api/v1/app-auth/{appId} (appId URL-encoded). BuildConfig.authMode (dart-define BANNA_AUTH_MODE, default `platform`) selects it in main.dart; it stays `platform` until the backend serves app-auth and the build workflow passes `app` (FE-6). Tests: auth 30 (+3), app 353 (+3), analyze clean, check_rules OK |
| 28 Nov | LOCAL: T-FE2 review fixes | Sign-out order restored to the original (bearer, session id and loaded groups cleared, profile reset, then sign-in screen) via onSessionEnding/onSessionEnded and pinned by a test; the add-to-cart connector test now asserts the new entry (product, quantity 2, size, colour) is in the cart. Tests: app 355, analyze clean, check_rules OK |
| 28 Nov | LOCAL: T-FE4 empty app id | SpringBootAuthRepository.forApp/appBasePath throw ArgumentError for an empty or blank appId (no /app-auth//login). Tests: auth 31, app 354, analyze clean, check_rules OK |
| 28 Nov | LOCAL: T-FE3 neutral shell | PreviewShell, PreviewTab and previewTabs moved from app/lib/preview_shell.dart to app/lib/shell/preview_shell.dart (imports only app_core and material_ui, nothing from builder code); new tabsWithRoutes() keeps only tabs whose route is registered and the platform preview uses it. Platform behaviour unchanged. Tests: app 356 (+2), analyze clean, check_rules OK. The generated app's home using this shell is wired in FE-5 |
| 28 Nov | LOCAL: T-FE5 compose + generated entry | Connector interface; tools/compose.dart with data-only feature-factories.json writes registry.g.dart; main_generated.dart (app auth mode hardcoded, fails fast on empty BANNA_APP_ID, store shell home); check_rules bans builder imports (shown failing/passing). Web build of main_generated passes; bundle needs an Android SDK (not available). Tests: app 364, analyze clean |
| 28 Nov | LOCAL: T-FE6 build workflow | build-apk.yml composed path (compose, -t main_generated, BANNA_AUTH_MODE=app, library_ref, sha in notes, android-arm/arm64), gen_app.sh sha suffix, docs/evidence/FE-6-dispatch.md. Local web proof of a composed subset passes; real run is the Owner's dispatch |
| 28 Nov | LOCAL: T-FE7 preview via app-user session | PreviewSession swaps to a tpl-store app token for the store preview and restores the owner token (also on error); +7 tests, app 371, analyze clean. Not verified against a live backend |
| 28 Nov | LOCAL: T-FE9 restaurant values off the generated path | RestaurantDefaults (restaurant_config.dart) only for the platform and the restaurant template; BuildConfig.restaurantId/restaurantName empty/app title for store and others; catalog load skipped without a restaurant id; wizard hint no longer names a restaurant. +3 tests, app 374 |
| 28 Nov | LOCAL: T-FE6 fix review | Package id = a + 12 hex sha256(appId); library sha only in versionName and notes; aapt proof step; evidence/FE-6-dispatch.md |
| 28 Nov | LOCAL: T-FE7 contract test | Exact backend login/preview bodies (BE-2 MockMvc run) as fixtures; parser tests in features/auth (+2, auth 33) and in preview_session_test (+1, app 375) |
| 28 Nov | LOCAL: T-FE8 store admin | StoreAdminRepository (fake + Spring on /store-admin), cubit, 3-tab screen, store-only button on app page; admin +10, app +2 (app 377) |
| 28 Nov | LOCAL: T-FE10 composition matrix | tools/composition_matrix.sh + CI job; seed 7: 6/6 OK; deliberate bad import: 0/2 |
| 28 Nov | LOCAL: T-FE8 contract test | 9 backend store-admin golden files (sha256 verified) + parser tests (admin +5 = 36) |
| 28 Nov | LOCAL: T-FE8 loopback | store_admin_loopback_test: golden responses over real HttpApiClient (admin 37) |
| 28 Nov | LOCAL: compose hardening | parseFeatureList (trim, drop empties) + 3 tests: trim, typo/case/space fail with clear error, CLI exit 2 writes nothing (app 380) |
