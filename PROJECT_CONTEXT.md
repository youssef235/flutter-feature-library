# PROJECT_CONTEXT.md

Living document. Updated with EVERY push (part of the definition of done).
Written for a reader with zero repo access: structure, status, contracts,
rules. No full code.

Last updated: 27 Nov 2026, ~18:00 EET. Published (origin/main, live on
Cloudflare Pages): d261808. Local commits not yet published: content-slice
work (icon/image fields from the backend, waiting for the backend fields to
go live), the admin package, and the dependency map.

## 1. Goal

بَنّاء (Banna) is a multi-tenant SaaS app-builder platform. A non-technical
client picks a template (restaurant, store, bookings, blank), picks the
components (features) they want, picks colors, and gets a real Android app
(APK now, AAB later) built by CI. Customization is the number one feature:
custom apps, colors, features. The quality bar is a launched, market-ready
product, not a demo. The Arabic UI is the primary language (RTL).

Future surfaces (web admin dashboards for generated apps, desktop control
apps, websites) must be composition on the same base, not new projects.

## 2. Two repos

1. `flutter-feature-library` (private, github youssef235). Flutter monorepo.
2. `app-builder-backend` (Spring Boot 3, Java 17). One shared multi-tenant
   backend for the platform and all generated apps. Auto-deploys to
   SnapDeploy (free tier, containers sleep). Database: Neon Postgres.

Live platform web build: **https://www.benaa.site** - the official address,
and the only host to name in a document, a share or an OAuth client. It is the
Cloudflare Pages project `app-builder-demo`; that project's own host,
`app-builder-demo.pages.dev`, is the underlying address and redirects to the
custom domain. Built by the Flutter side, deployed by Cloudflare Pages on push
to `main`.

## 3. Flutter repo layout

```
core/                 app_core: events bus, navigation (FeatureModule,
                      FeatureContext), networking (ApiClient, bearer token),
                      storage (KeyValueStore), theme (Midnight tokens,
                      MidnightTint, MidnightThemeConfig)
features/<id>/        30 feature packages, each: lib/src/{data,domain,
                      presentation}, <id>_config.dart, <id>_events.dart,
                      <id>_feature.dart, module.yaml, test/, README
app/                  host app (banna_app). main.dart wires features and
                      events. apps_store.dart (apps list, per user, device
                      local for now), app_pages.dart (wizard, details,
                      templates, help), home_screen.dart (dashboard),
                      components_screen.dart, build_config.dart
                      (dart-defines for generated apps)
design/               reference PNGs per surface (source of truth for UI)
tools/                gen_app.sh (package id + label), unconst.py (codemod)
.github/workflows/    build-apk.yml (workflow_dispatch)
README.md             standing rules 1-30
PROGRESS.md, TESTS.md, SCREEN_MAP.md, ARCHITECTURE.md, ROADMAP.md,
PROJECT_CONTEXT.md, docs/ (dependency map, flows)
```

Features (30, incl. admin and theme_mode): auth, profile, settings, notifications, addresses; restaurant:
catalog, cart, orders, favorites, rating, coupons, loyalty, support; store:
store_catalog, store_cart, store_payment, store_orders, store_favorites,
store_coupons, store_support; bookings: booking_catalog, booking_flow,
my_bookings, booking_reminders, booking_rating, booking_search,
booking_branches, booking_chat; theme_mode; admin (dashboard package, not
wired to the app).

## 4. Feature contract (current)

- Strict layers: data (repository implementations over the Spring Boot API,
  DTOs), domain (entities, repository interfaces, pure Dart), presentation
  (Cubit, screens, widgets).
- Rule 11: features never import each other. Cross-feature behavior goes
  through typed events on the core EventBus. The host wires events in
  `app/lib/main.dart`.
- Rule 9: behavior is configuration (`<id>_config.dart`) declared in
  `module.yaml`.
- Rule 12: presentation is pure UI, no business logic.
- `module.yaml` fields: id, name, version, category, dependencies,
  compatible_with (hand written today, to be generated), conflicts,
  provides, requires, files, configuration.
- Each feature mounts through `FeatureModule` (id, title, routes,
  initialRoute). Repositories have Fake (offline) and SpringBoot
  implementations. The host picks SpringBoot when `API_BASE_URL` is set.
- Tests required per feature; app has composition tests.

## 5. Platform behavior today

Working and verified on the live site (mobile viewport, real taps):
- Register/login against the backend, session persisted across reloads.
- Dashboard with per-user apps (new account starts empty), new-app wizard
  (template, name, components, build), details, rename, delete, edit
  components, templates page, help.
- Template previews (restaurant, store, bookings) load real data from the
  backend.
- Backend modules live for the customer-facing features, all under `/api/v1/`.

Also live since the J1-J4 and preview batches: booking reschedule, rating,
Arabic backend error messages, per-template preview shells, retry buttons on
failed loads, and (d261808) the wizard components step with search, filters
and partner hints (confirmed live 27 Nov, phone viewport).

Built locally, not published, not live-verified:
- Icons and images read from backend `iconKey`/`imageUrl` fields (store,
  cart, favorites, orders, restaurant dishes, booking catalog). Publish waits
  for the backend fields.
- `features/admin`: admin dashboard package against the contract draft, not
  wired to the app or to an app id (waits for per-app content separation).
- Known gaps: details screen count goes stale after editing components; the
  order tracking map is static; the theme_mode screen shows light on the dark
  platform; the generator ignores schemaVersion; the profile screen has an
  older style; the dependency rules are documented but not yet enforced by the
  wizard or the server.

Not real yet (stated honestly):
- Apps list is stored on the device only. The backend apps module (CRUD,
  build endpoints, status, download proxy, GitHub webhook) was pushed by the
  backend side at ~01:54 and is being smoke-tested.
- The dashboard build progress is time-based, not tied to a real build.
- Preview shows the whole template, not only the selected components.
- One restaurant screen id is hardcoded in main.dart (to be removed with the content separation).

## 6. APK pipeline

GitHub Actions `build-apk.yml`, `workflow_dispatch` inputs: build_id, app_id,
app_name, template, features (comma list), theme_mode, primary_color,
secondary_color, api_base_url. `tools/gen_app.sh` sets the Android package id
(`app.a<16 hex of sha256(app id)>`, or the id the platform passes) and label. The app reads dart-defines BANNA_APP_ID,
BANNA_APP_NAME, BANNA_TEMPLATE, BANNA_FEATURES, BANNA_THEME_MODE,
BANNA_PRIMARY, BANNA_SECONDARY, API_BASE_URL. Output: private GitHub Release
tag `apk-<build_id>`, asset `app-<app_id>.apk`. Debug signing in v1.

Verified: trial run 45912926839 succeeded in 7m44s, APK 52.1 MB. The backend
triggers builds via dispatch (fine-grained token, Actions scope, this repo
only), tracks state through a workflow_run webhook (HMAC) with API polling as
fallback, and streams the APK through a download proxy.

Limit: the generated APK still contains all 30 features. The host imports
them all; BANNA_FEATURES only selects at runtime. A real `compose.dart` that
generates the host per scenario is planned.

## 7. Backend contract for apps

App object: {id, name, template, features, settings, createdAt, updatedAt}.
`settings` is stored verbatim JSON, for example
`{"template":"restaurant","features":[...],"theme":{"primaryColor":"#0D9488",
"secondaryColor":"#4F46E5"}}`. POST/PUT accept {name, settings}. Endpoints:
CRUD `/api/v1/apps`, `POST /api/v1/apps/{id}/build`,
`GET /api/v1/apps/{id}/build/{buildId}`,
`GET /api/v1/apps/{id}/build/{buildId}/download`. Env vars on the backend:
GITHUB_DISPATCH_TOKEN, GITHUB_REPO, GITHUB_WORKFLOW_ID, GITHUB_WEBHOOK_SECRET.

## 8. Theme system (in progress)

- Platform stays dark (Midnight look). Generated apps default to a light
  neutral look with the client's colors on top. Dark mode is an optional
  composable feature, `theme_mode` (package `features/theme_mode`, v0.1.0):
  the user picks light, dark or system; it emits `ThemeModeChanged`
  (schemaVersion 1) and the host applies it. Config: default_mode,
  persist_choice. Not in any template by default; add it per app.
- `MidnightThemeConfig` (core): `light` flag, `primary`, `secondary`.
  `MidnightTint.amber/sky/violet/platform` are getters that apply the app
  colors. `Midnight.bg/ink/muted/label/line/glass` read the light flag.
- Proven: recolor of primary/secondary works on the booking home screen
  (tests plus rendered screenshots).
- Done (local, tested): brand accent colors (sky, violet, amber) and their
  ink colors inside 40 feature files now come from MidnightTint, so
  primary/secondary recolor every accent. Light mode renders readable on the
  bookings home screen. All feature suites, core and app tests pass.
- Not done: about 136 hardcoded colors remain (dark surface fills such as
  0xFF0C3B5C, avatar gradients, status red/green by design). Light mode must
  be reviewed visually per template (restaurant, store, bookings) before it
  ships. The preview inside the platform does not apply an app's theme yet.

## 9. Verified architectural debt (from the owner's review, all confirmed)

1. Duplicate feature copies: cart/store_cart, catalog/store_catalog,
   coupons/store_coupons, favorites/store_favorites, orders/store_orders,
   support/store_support. Line counts (base / store): cart 1015/1509,
   catalog 1521/2923, coupons 739/691, favorites 608/602, orders 2091/1342,
   support 739/785. To merge into one feature each, via tint and config.
2. Host imports all 30 features statically; no real generator.
3. Ten `*format*` files and 8 differently named Arabic-digit helpers
   (arabicDigits, bookingArabicDigits, cartArabicDigits, cartDigits,
   catalogDigits, flowArabicDigits, myBookingsDigits, ordersDigits). Direct
   `DateTime.now()` (10) and `toStringAsFixed` (8) in feature code.
4. Core is thin: no Money type (amounts are double), no Result/error type,
   no pagination, no l10n (Arabic strings hardcoded).
5. Events may carry display data and have no schemaVersion (to verify).
6. `compatible_with` is hand written (14 names in store_cart).
7. CI: only build-apk.yml exists, no analyze or test step. About 104 test
   files exist and run locally.

## 10. Standing rules (summary, full text in README.md)

Clean Architecture layers; Bloc/Cubit; Spring Boot pairing; features never
import each other (rule 11); config plus module.yaml (rule 9); presentation
is pure UI (rule 12); no "demo" wording anywhere; design PNGs are the source
of truth; screens without a reference are designed by us; tests green and
analyzer clean before every push; nothing goes live without approval of the
screenshots; rules 18-25 (no duplicate features, real composition, one
dynamic theme layer, shared core utilities with Money, clean events with
schemaVersion, generated compatible_with, CI on every push, backend follows
the same spirit).

## 11. Priority order and plan

User directive: foundation first, new features and templates wait.
1. Replace hardcoded colors with theme tokens, then light-mode screenshots
   per template under two themes. Then `theme_mode` feature.
2. Backend-wire every remaining static screen; preview from selected
   components; per-app settings stored on the backend.
3. `ci.yml`: per-feature matrix with path filters on push, full matrix
   nightly, composition scenarios including a negative one that must fail.
4. Move digit and format helpers and a Money type into core. Merge store_*
   duplicates (easy pairs first: coupons, favorites, support). Clean events.
5. `compose.dart` host generator; generated `compatible_with`.
6. ARCHITECTURE.md with a worked example feature, plus the recorded
   decisions below.

## 12. Recorded decisions (post-MVP, documentation only for now)

- Store publishing happens from the client's own Apple and Google accounts
  with a publishing assistant (checklist, store page text, privacy policy
  template, image dimensions). Apple rule 4.2.6 rejects template apps
  submitted from the generator's account.
- Delivery package: AAB, APK, source, lockfile. Per-app keystore handed to
  the client once, encrypted, passwords masked in logs. Recommend Play App
  Signing. versionCode increments per build.
- Pricing direction: subscription tiers (free watermarked debug APK, monthly
  store publishing, expensive full-source tier).
- Backend is multi-tenant shared: one backend for all generated apps.
- External services follow the feature contract: notifications are a feature
  with a provider-agnostic contract plus an FCM implementation; OTP is a
  verification contract with swappable providers (Firebase phone auth first,
  paid SMS later). No external service is hardcoded into core.
- Dependency policy: pubspec.lock committed; upgrades happen on a separate
  branch where the full CI matrix must pass; Flutter version pinned in
  workflows.

## Business model (decided by the owner)

Binaa is a subscription-based SaaS, not freelance one-off client work.
Confirmed by the owner in his own words on 27 Nov 2026 at 4:08 AM.

- Revenue is recurring subscription pricing, with tiers.
- Source-code delivery is a separate, expensive tier. It is not part of
  the base subscription.
- Advisors must not design around one-time project fees or per-client
  custom development as the main model.
- Exact prices and tier contents are not fixed yet. Advisors propose them
  inside the subscription frame.
- Build allowances and support limits are bounded per tier, because CI is
  on a free tier and finite.

## Zero manual maintenance (owner's standing rule)

Stated by the owner on 27 Nov 2026 (voice note, 4:22 AM): no manual update
work. Dependency watch (Dependabot for pub and GitHub Actions) opens PRs
automatically. The CI matrix plus the nightly run catches a package bump
that breaks features composing together. A red run opens a GitHub issue
and is reported to the owner. Fixes arrive as ready PRs. Not yet done:
auto-merge was added for minor/patch; Dependabot PRs are not yet reviewed.

## The "strong MVP" bar (owner's definition)

Stated by the owner in a voice note on 27 Nov 2026 at 4:25 AM. All of this
comes before any new feature or new app idea.

- Client self-serve delivery: app, admin dashboard, backend, APK, AAB and
  full source.
- BYOK (bring your own keys) with automatic validation: Firebase, Maps,
  Paymob and Stripe keys, with clear messages when a key is invalid.
- A foundation that can be extended later to web, desktop and ERP.

Status: none of the three is done yet. Keys and delivery packaging are
designed in ARCHITECTURE.md terms only.

## Roadmap criteria

See ROADMAP.md at the repo root. Its eight criteria are the standing review
criteria for every feature.

## Standing rule: no new features until the foundation is done (owner, 27 Nov)

Zero new feature builds until the foundation is fully done: the 5 foundation
phases plus the readiness gates in the backend REQUIREMENTS.md, tested and
verified. The "1-5 features daily" goal is suspended until then. Work order:
current fixes and testing queue first, then foundation work (AAB, signing,
schemaVersion generator support, composition tests, as the phases require).
When the foundation is complete the owner tests it himself, and only after
that gives the new feature and app list.

## Standing rule: TESTS.md

[TESTS.md](TESTS.md) is the living test record. Read it every session and
update it in the same commit as any test-affecting change.

## 13. Operating constraints

- Private repo: 2000 free CI minutes per month. Use path filters.
- Never commit secrets. The database credential is not stored here.
- ARCHITECTURE.md and ci.yml exist; the nightly run has not run yet.
- Push to GitHub only per approved sha, with a short-lived token that is deleted
  right after. Deploys go through the backend side.
- Reports are in Arabic with screenshots; honest about what is not real.

## Feature dependencies (Youssef's direction, 27 Nov 2026, high priority)
Dependencies between features are mandatory, not suggestions: a purchase needs
the cart and the product catalog, booking needs a way to choose a specialist,
there is no sign-up without sign-in. The real customization is in the sub-parts
(notifications on/off, search bar, and so on). The platform must stop wrong
combinations at build time so generated apps are usable products. The map is
docs/feature-dependencies.json (generated view: docs/feature-dependencies.md,
checked by tools/check_rules.sh). Platform UX gets the same care as features,
backend and tests.

## Product directives (owner, 27 Nov 2026)

Content comes from the backend and is controlled from the dashboard; features
are built complete (frontend, backend, dashboard); responsive web-first;
mandatory dependencies; precision over speed, no marketing wording. Full text
is rules 26-30 in README.md. User flows per template: docs/flows.md.

- بَنّاء web: apps and builds live on the backend (`/api/v1/apps/{userId}`, `.../build`, `.../builds/{id}`, `.../download`). `AppsStore` is server-first; the old on-device list is uploaded once. Status values: QUEUED, DISPATCHED, IN_PROGRESS, SUCCESS, FAILURE, TIMED_OUT.
