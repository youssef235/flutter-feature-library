# Evidence archive (Phase 1)

Verbatim copies of the Section 6 evidence blocks of Phase 1 tasks, moved out of docs/AGENT_TASKS.md on 2026-11-30 so Section 6 stays readable. Text is unchanged, including status labels as they were at the move. Phase 1 is recorded as CLOSED in Section 8; this file changes no status. Moved by the frontend lane on the Architect request relayed by the Owner (SYNC update 2). Kept in AGENT_TASKS.md: the template, Evidence R1 (both blocks), OS-16 and the v4 block.

### Evidence T-FE1  (status: DONE-CLAIMED)
Commit: 7c07287      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - flutter analyze (app) -> No issues found
  - flutter test (app) -> 345 passed, 0 failed (was 341; +4 in test/core_connector_test.dart); after 4b67b0f: +1 order test (355 total counting FE-2)
  - tools/check_rules.sh -> feature dependencies OK: 30 features, rc 0
Files changed: 6 (+261/-106): new app/lib/connectors/core_connector.dart, new app/test/core_connector_test.dart, main.dart (core wiring replaced by CoreConnector(...).mount()), TESTS.md, PROGRESS.md, docs/AGENT_TASKS.md
Moved: session-expired 401 hook, UserSignedIn bearer stamp + profile forwarding, ProfileSignOutRequested (preview pop rule), UserSignedOut bearer clear + profile reset, SettingsUpdated -> theme/locale, ThemeModeChanged. Widget-state parts are callbacks (onSessionStarted/onSessionEnded/onSettingsApplied/onLightChanged); the rest of the sign-in routine (lazy groups, booking forwarding, /home navigation) stays in main.dart inside onSessionStarted, same order.
Out-of-scope edits: none
Notes / deviations from spec: RESOLVED in commit 4b67b0f ("T-FE2: fix review"): the original sign-out order is restored (bearer cleared, onSessionEnding clears session id and loaded groups, profile reset, onSessionEnded shows the sign-in screen) and pinned by core_connector_test 'sign-out order'. No deviation remains. Not verified on a device or live: no deploy, behaviour parity covered by the existing 341 tests (incl. preview_signout_test) plus new unit tests. features/auth sessionExpiredMessage import unchanged.

### Evidence T-FE2  (status: DONE-CLAIMED)
Commit: 6f9147a      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - flutter analyze (app) -> No issues found
  - flutter test (app) -> 350 passed, 0 failed (was 345; +5 in test/store_connector_test.dart)
  - tools/check_rules.sh -> OK, 30 features, rc 0
Files changed: new app/lib/connectors/store_connector.dart, new app/test/store_connector_test.dart, main.dart (store blocks replaced by _storeConnector), TESTS.md, PROGRESS.md
Moved: favorite-toggle block (old main.dart 531-568), StoreProductAddedToCart (569-579), StoreOrderPlaced (638-646), store loadFor group (767-773, payment total 0 as-is), store catalog ensure-loaded wrapper. `requires` = 7 store feature ids; every partner is optional (null-safe).
Tests: connector does nothing and does not throw when store_cart (or every store feature) is absent; add-to-cart reaches the cart; heart tap while signed out persists nothing; requires list.
Out-of-scope edits: none. Restaurant blocks untouched.
Notes / deviations from spec: none. Not verified on device or live (no deploy).

### Evidence T-FE2 review fixes  (status: DONE-CLAIMED, supersedes the counts above)
Commit: 4b67b0f "T-FE2: fix review"      Branch: mvp/sprint-1
1. Acceptance test that the store connector does nothing and does not throw when store_cart is absent: app/test/store_connector_test.dart, test "does nothing and does not throw when store_cart is absent" (catalog mounted, no cart; emits StoreProductAddedToCart and StoreOrderPlaced, calls loadFor and ensureCatalogLoaded). A second test covers no store feature at all.
2. FE-1 sign-out order: original order restored (see FE-1 notes) and pinned by app/test/core_connector_test.dart "sign-out order: bearer cleared, ids cleared, profile reset, then nav" (asserts bearer=null and profile still ready at onSessionEnding, profile initial at onSessionEnded).
3. add-to-cart test now asserts the cart gained exactly one entry with productId sp-air-runner, quantity 2, size M, colour Black and no error message.
Counts at 4b67b0f: flutter test (app) 354 passed, 0 failed; analyze clean; check_rules OK.

### Evidence T-FE4  (status: DONE-CLAIMED, re-confirmed after the FE-2 fix)
Commit: a9cbb32      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - flutter analyze (app, features/auth) -> No issues found
  - flutter test features/auth -> 30 passed (was 27; +3 path-mode tests)
  - flutter test app -> 353 passed (was 350; +3 in test/auth_base_path_test.dart)
  - tools/check_rules.sh -> OK, rc 0
Files changed: features/auth SpringBootAuthRepository (basePath + .forApp + appBasePath), its test, app/lib/build_config.dart (authMode, authBasePathFor, authBasePath), main.dart (passes BuildConfig.authBasePath), new app/test/auth_base_path_test.dart, TESTS.md, PROGRESS.md
Review additions (304d17a): forApp/appBasePath throw ArgumentError for an empty or blank appId (test 'forApp rejects an empty app id'); features/auth tests now 31, app 354.
Existing platform auth tests unchanged: `git diff --numstat` on features/auth/test shows one file touched, features/auth/test/data/spring_boot_auth_repository_test.dart, +70 -0 (only new tests added, no existing line edited); the other auth test files have no diff.
D14 recorded in section 3: the generated store app must not depend on BANNA_AUTH_MODE (FE-5 hardcodes app mode and fails fast without BANNA_APP_ID; FE-6 passes BANNA_AUTH_MODE=app and checks a store build never resolves to platform).
Out-of-scope edits: none
Notes / deviations from spec: the spec says generated apps use /app-auth/{appId}. I added a dart-define BANNA_AUTH_MODE (default `platform`) so nothing changes for existing builds and the live preview, because the backend has no app-auth endpoints yet. FE-6 (workflow) should pass BANNA_AUTH_MODE=app together with BE-2. Question for the Architect: confirm this opt-in switch, or make `app` the default for generated builds now.

### Evidence T-FE3  (status: DONE-CLAIMED)
Commit: c591261      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - flutter analyze (app) -> No issues found
  - flutter test (app) -> 356 passed, 0 failed (was 354; +2 in test/preview_shell_test.dart)
  - tools/check_rules.sh -> OK, rc 0
Files changed: git mv app/lib/preview_shell.dart -> app/lib/shell/preview_shell.dart (imports only app_core and material_ui); new tabsWithRoutes(); main.dart and app_pages.dart import the new path and the platform preview uses tabsWithRoutes; preview_shell_test and preview_signout_test import path updated; TESTS.md, PROGRESS.md, AGENT_TASKS.md section 8.
Tests: tabsWithRoutes keeps only registered routes; a widget test shows the store shell lists only the tabs whose routes exist (catalog and cart present, orders and profile absent, so those two tabs are not drawn).
Out-of-scope edits: none
Notes / deviations from spec: the spec line "the generated home is the store shell, not ComponentsScreen" needs the generated entry point, so it is wired in FE-5 (main_generated.dart). In FE-3 the platform main.dart still shows ComponentsScreen for generated builds, unchanged behaviour. Not verified on device or live.

### Evidence T-BE-1  (status: DONE-CLAIMED)
Commit: c10a12a      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> 338 tests, 0 failures, 0 errors (baseline a92994e = 329, +9 new in common/security/TenantCoreTest)
  - New tests: platform token claims, app token claims, legacy token (no typ) = platform, app token without appId rejected, filter fills TenantDetails, platform helper, app token on /api/v1/apps/** -> 403 WRONG_TOKEN_TYPE (MockMvc), platform token on an app-only route -> 403 (filter with test policy), policy defaults.
Files changed: auth/domain (TokenType new, AuthenticatedUser +type/appId, TokenIssuer +issueForApp default), auth/data (JjwtTokenIssuer, JjwtTokenVerifier), common/security (TenantDetails, TenantContext, RouteClassPolicy new; JwtAuthenticationFilter), test TenantCoreTest.
Out-of-scope edits: none
Notes / deviations from spec: the APP-ONLY list in RouteClassPolicy is EMPTY on purpose. Putting /store/**, /store-cart/** etc. there now would 403 every existing store test and the live platform preview (they use platform tokens). BE-4 fills the list when the store tests move to app tokens. The PLATFORM-ONLY list is active: /api/v1/apps/**, /api/v1/store-admin/**. 403 body is {"message","code":"WRONG_TOKEN_TYPE"}. TokenIssuer.issueForApp is a default method so existing lambdas still compile.

### Evidence T-BE-2  (status: DONE-CLAIMED)
Commit: 0962aca      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> 346 tests, 0 failures (+8 in appusers/AppUsersAuthTest)
  - Covered: register returns typ=app token with appId and an au_ id; login ok / wrong password 401 INVALID_CREDENTIALS; duplicate email in the same app 409 EMAIL_TAKEN (case-insensitive); same email in apps A and B = two users with different ids, A's password fails on B; user only in A fails login on B; unknown app 404 APP_NOT_FOUND; preview works for tpl-store (same user on repeat), rejected 403 PREVIEW_NOT_ALLOWED for a normal app; invalid email 400; an app token on /api/v1/apps/** -> 403.
Files changed: new module appusers (domain/data/presentation), apps AppsRepository.existsById (+impl, +test fake), SecurityConfig permits /api/v1/app-auth/**, AppUsersBeansConfig.
Out-of-scope edits: AppsServiceBuildTest.FakeApps got one line (existsById) because the interface gained a method.
Notes / deviations from spec: table app_users unique (app_id,email), emails stored lower-case (that is the lower(email) rule); the preview user is a fixed per-template user preview@template.invalid created on demand. appusers has its own request/error DTOs (no import of auth's presentation). PasswordHasher and TokenIssuer are reused from auth's domain. No Flyway: ddl-auto creates the table.

### Evidence T-BE-3  (status: DONE-CLAIMED)
Commit: d99105b      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> 351 tests, 0 failures (+5 in common/features/FeatureGateTest)
  - AT-4: app without store_coupons -> GET /store-coupons/{au_id} = 403 {"code":"FEATURE_NOT_ENABLED"}; app with it -> 200. A catalog-only app gets 403 on cart, orders, favorites, payments, support and 200 on store/home. Platform token is not gated (as today). tpl-* apps have every feature on.
Route table (route -> class -> required feature when the token is an app token):
  /api/v1/auth/**, /api/v1/app-auth/** -> open
  /api/v1/apps/**, /api/v1/store-admin/** -> PLATFORM-ONLY (enforced now) -> none
  /api/v1/store/** -> BOTH today, APP-ONLY from BE-4 -> store_catalog
  /api/v1/store-cart/** -> same -> store_cart
  /api/v1/store-orders/** -> same -> store_orders
  /api/v1/store-coupons/** -> same -> store_coupons
  /api/v1/favorites/** -> BOTH (D13) -> store_favorites
  /api/v1/payments/** -> BOTH (D13) -> store_payment
  /api/v1/support/** -> BOTH (D13) -> store_support
  /api/v1/profiles, settings, notifications -> BOTH -> none (BE-5)
  restaurant/booking routes -> unchanged, not gated, platform tokens as today
Files changed: common/features (port, FeatureGate, @RequiresFeature, interceptor, exception handler), FeatureGateConfig, apps/data/AppsEnabledFeaturesAdapter, @RequiresFeature on 7 controllers.
Out-of-scope edits: none
Notes / deviations from spec: the spec says controllers call FeatureGate.require; I used a class-level @RequiresFeature plus an interceptor that calls FeatureGate with the appId from the token (no constructor changes, one place). Say if you want explicit calls instead. The adapter reads the features string of the app row by appId only (the token already proved the app).

### Evidence coupons merge (Architect Q3, before BE-4)
Commit: 6749b81 (merge commit)      Branch: mvp/sprint-1
  - git merge --no-ff coupons/local -> clean, no conflicts (30 files, +516/-39)
  - mvn -q test -> 358 tests, 0 failures (351 + 7 coupon tests)

### Evidence BE-4 (DONE-CLAIMED, commit see git log "T-BE-4")
- Commands: `mvn -q test` -> 364 tests, 0 failures, 0 errors (was 358; +6: StoreScopingAcceptanceTest 5 = AT-1, AT-2, AT-3 real routes, AT-7 + D13 own 200/other 403, D13 feature-off 403; FeatureGateFailsClosedTest 1). No test removed; store/cart/orders/coupons tests moved to app tokens on tpl-store (`SecurityTestSupport.registerAppUser`) or take appId.
- Scope: app_id on store_categories, store_products, store_reviews, store_cart_entries, store_cart_coupons, store_orders, coupons, coupon_uses (indexes/uniques on the entity). Favorites/payments/support: NO app_id (D13); gate + OwnershipGuard only.
- APP-ONLY = /api/v1/store/**, store-cart, store-orders, store-coupons. BOTH = everything else non-platform.
- D15 (a)-(d) done; annotations moved to common/presentation; `@NoFeatureGate(reason)` added, unused so far.
- Owner must DROP before deploy (ddl-auto cannot add NOT NULL app_id or change the coupons key on live rows): store_categories, store_products, store_product_sizes, store_product_colors, store_reviews, store_cart_entries, store_cart_coupons, store_orders, store_order_lines, store_order_steps, coupons, coupon_uses. Dropping coupons/coupon_uses loses live percent_off edits and usage rows; seeders recreate the catalog.
- Deviations: coupons get surrogate id `appId:code`; restaurant (food) coupons use app `_shared`; store tables keep PK `id`, lookups scoped by app_id; CouponCatalogRepository.find(code) -> find(appId, code); existsByUserId removed from StoreOrdersRepository (unused).
- Out-of-scope edits: none beyond tests/fakes needed by the signature changes and SecurityConfig comment for /api/v1/app-auth/**.

### Evidence BE-5 (DONE-CLAIMED, commit "T-BE-5")
- `mvn -q test` -> 366 tests, 0 failures (was 364; +2 in profile/AppUserCoreModulesTest: profile seeded from app_users email; settings, notifications, profiles 200 on own id and 403 on another id with an app token).
- Change: `AppUsersRepository.findById` (+impl); `AuthProfileIdentitySource` now looks in `users` then `app_users` (ids "au_" never collide). No controller change: these routes are BOTH, OwnershipGuard already keys on the token's user id.
- Platform behaviour unchanged (existing profile/settings/notifications tests pass untouched). No deviations, no out-of-scope edits.

### Evidence T-FE6 (status: DONE-CLAIMED, local; updated after the second Architect review)
Commits (real): 8415427 "T-FE6: build-apk composed path, library_ref, ..." (first version, sha suffix); 2bb32a7 (combined commit, message "T-FE9: ...; T-FE6: stable package id, aapt proof, dispatch doc": it holds the FE-6 stable-id fix, the aapt step and docs/evidence/FE-6-dispatch.md next to the FE-9 code); 5fc46c7 (legacy package id unchanged, conditional on composition-supported.json). Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - YAML parse of build-apk.yml: ok. `bash -n tools/gen_app.sh`: ok. gen_app.sh twice with the same app id -> same package; different app id -> different package (below).
  - compose --features store_catalog + pub get + `flutter build web -t lib/main_generated.dart` (BANNA_AUTH_MODE=app): PASS. Tests app 374, analyze clean, check_rules OK.
Package id, two-case output: proof-store-1 -> app.banna.gen.a6b97141a9cb4 (twice, identical); proof-store-2 -> app.banna.gen.a290476efb505. Rule: a + first 12 hex of sha256(app_id). The library sha is not in the package id; it is in versionName (1.0.0-<sha7>), versionCode = run number, and the notes.
Workflow: library_ref input; composed path (compose, check_rules, -t lib/main_generated.dart, --target-platform android-arm,android-arm64, BANNA_AUTH_MODE=app, fail if the generated entry files mention BANNA_AUTH_MODE); legacy path unchanged (lib/main.dart, platform mode). New step runs aapt after the build and prints package id, label, versionName, size bytes, library sha to $GITHUB_STEP_SUMMARY and the release notes.
Diffstat: .github/workflows/build-apk.yml, tools/gen_app.sh, docs/evidence/FE-6-dispatch.md (replaces OWNER_DISPATCH_FE6.md), docs, TESTS.md, PROGRESS.md.
Out-of-scope edits: none. Deviations: (1) the task text said "sha suffix on the package id"; the later review says package id stable per app, applied. Apps built before this change had the old id (a<appid prefix>), so a new build installs next to them, not over them. (2) Not verified: the real GitHub run, aapt output on a real APK (the aapt step is untested; its sed patterns were tested on a sample badging text).
Workflows that run on push (section 2b): ci.yml: push only on `main` (paths core, features, app, tools, ci.yml), plus pull_request, nightly cron and manual. dependabot-automerge.yml: workflow_run of ci, merges Dependabot minor/patch PRs only. build-apk.yml: workflow_dispatch only. So pushing mvp/sprint-1 runs nothing and publishes nothing from the repo's workflows. netlify.toml says Netlify builds from source on push to main; whether Netlify also builds branch deploys is a Netlify site setting that is not in the repo and I could not check. Opening a PR from mvp/sprint-1 would run ci.yml.

### Evidence T-FE7 (status: DONE-CLAIMED)
Commit: af039a4      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - flutter test (app): 371 passed (364 before + 7 new). flutter analyze: no issues. tools/check_rules.sh: OK.
  - The 7 test names (app/test/preview_session_test.dart): uses the app token while open and restores the owner token; restores the owner token when the preview throws; a failed preview sign-in keeps the owner session and never opens; a 401 inside the preview does not sign the owner out; without a backend the preview just opens; the live path posts to the app-auth preview route (route and needsSession); the live path posts to the preview route and uses its token (loopback HTTP server).
Diffstat: app/lib/preview_session.dart (new), app/lib/main.dart (+2), app/lib/app_pages.dart (store preview only), app/test/preview_session_test.dart (new), TESTS.md, PROGRESS.md, docs/AGENT_TASKS.md.
Out-of-scope edits: none.
Contract test (complete): golden files written by the backend (AppAuthContractFixturesTest, commit 04e41bc as reported by the backend) are in docs/contracts/app-auth-register.json, app-auth-login.json, app-auth-preview.json (token PLACEHOLDER.APP_TOKEN.SIGNATURE, user id au_00000000-...). sha256 (updated: register and login regenerated by the backend on a normal app, appId 00000000-0000-0000-0000-0000000000a1, status codes asserted in the backend test): register and login 340f2d717d7928d81eb524eb9542c4614a77d5bc04dd74ee56b7fc885271bf34 (identical files), preview 27d69207cb016c2f4d463e6be1478fe0e5f3c400a28f9fa0cbcfe31596676204; both match the values the backend reported. Parser tests: features/auth/test/data/app_auth_contract_test.dart (login, register, preview through SpringBootAuthRepository.forApp; auth 34 total) and app/test/preview_session_test.dart (preview token read from the golden preview file; app 375 total). Production note: register on tpl-* returns 403 REGISTER_NOT_ALLOWED.
Deviations / not verified: the live line (local backend, demo products, screenshot) is deferred to the BE-8 local run (Architect).

### Evidence T-FE9 (status: DONE-CLAIMED, scope per the Architect: no restaurant values on the generated path, wizard sends selected features; app page layout untouched)
Commit: 2bb32a7 (code and tests; evidence block added in 7389bf1)      Branch: mvp/sprint-1
Commands run + result: flutter test (app) 374 passed (+3 in restaurant_config_test.dart); analyze clean; check_rules OK.
Grep (run from repo root, at 2bb32a7 and later): `grep -rn "rest-sharq\|مطعم الشرق" app/lib features/store_*/lib | grep -v restaurant_config.dart` -> output: (empty, exit 1). Test count at 2bb32a7: flutter test (app) 374 passed. The only place with the sample restaurant is app/lib/restaurant_config.dart (RestaurantDefaults), returned by BuildConfig only when template is empty (platform) or `restaurant`; an explicit BANNA_RESTAURANT_ID / BANNA_RESTAURANT_NAME wins. For store, bookings and blank builds the id is empty (catalog load is skipped) and the checkout name is the app title. Wizard hint 'مثال: مطعم الشرق' replaced by 'مثال: اسم تطبيقك'. The wizard already sends the selected components (toLocalJson 'components', AppModel features) and composed builds receive them as BANNA_FEATURES; no change was needed there.
Diffstat: app/lib/restaurant_config.dart (new), build_config.dart, main.dart (2 spots), app_pages.dart (hint only), app/test/restaurant_config_test.dart (new), TESTS.md, PROGRESS.md.
Out-of-scope edits: none. Not verified: no live check; test fixtures under app/test still use the sample restaurant name (restaurant tests, intended).

### Evidence T-FE8 (status: DONE-CLAIMED, on the in-memory API; not run against a live backend)
Commit: see git log (`T-FE8:`)      Branch: mvp/sprint-1
Commands run + result (counts): flutter test app 377 passed (375 + 2), features/admin 31 passed (+10 in store_admin_test.dart), features/auth 34 passed. flutter analyze: no issues in all three. tools/check_rules.sh: OK (30 features, generated app imports OK).
What it does: features/admin/lib/src/store_admin/ holds StoreAdminRepository (domain), FakeStoreAdminRepository (in memory, same rules as BE-6: server ids, CATEGORY_NOT_EMPTY, order transitions), SpringBootStoreAdminRepository on store-admin/{appId}/categories|products|orders with the platform owner token, StoreAdminCubit and StoreAdminScreen (tabs: الأقسام / المنتجات / الطلبات, Arabic empty, error and retry states). The generic admin was not changed. Paging: one constant storeAdminPageBase = 0 (BE-6: 0-based), size 20, the repository follows `total`. No stock field. Rating and sold are shown read-only and never sent. imageUrl must be http(s) (client check plus backend INVALID_IMAGE_URL). Only the valid next statuses are offered (PREPARING -> ON_THE_WAY|CANCELED, ON_THE_WAY -> DELIVERED|CANCELED); backend 409 INVALID_TRANSITION is mapped to Arabic.
App page: a "إدارة المتجر" button only when the template is store (app_pages.dart, one conditional block under the preview row, layout untouched). app/pubspec.yaml gets feature_admin outside the compose markers (builder-only, not a composed feature). Repository is the Spring one when the host has the shared client, else the in-memory one.
Tests: add, edit, delete category; delete category with products shows the error and keeps it; add (bad price refused), edit, delete product; order status change offers only valid options; load failure shows message and retry; empty states; fake refuses invalid transition and non-http image; Spring repo: paging from base 0 following total, body has no stock/rating/sold, PATCH status route, 409/403 mapped; app: button present for store, absent for restaurant.
Golden contract (added after the backend's StoreAdminContractFixturesTest): 9 files docs/contracts/store-admin-*.json (categories-list, category-create, category-not-empty-409, invalid-name-400, invalid-transition-409, order-status, orders-list, product-create, products-list) copied byte for byte; `cd docs/contracts && sha256sum -c SHA256SUMS` -> 9 OK (official sums from the backend, same file). Parser tests: features/admin/test/store_admin_contract_test.dart (+5, admin 36). Update 2026-11-28: product-create and products-list goldens now carry imageUrl https://cdn.example.com/runner.png (backend files byte for byte, 12 OK, parser test asserts it; admin 38). Owner never sends rating, ratingCount or soldCount (display only; the request bodies are asserted to contain none, and no stock).
Transport check (not a live backend run): features/admin/test/store_admin_loopback_test.dart replays the 9 golden responses from a loopback HTTP server through the real HttpApiClient (base `.../api/v1/`, trailing slash as apiBaseWithVersion returns it) and SpringBootStoreAdminRepository: list/create/status/delete 204/409 over real HTTP, every request carries the owner bearer token, paging page=0&size=20. admin 37 tests. A LIVE check against the real backend was NOT done: no local backend runs on this box and using the live one needs a token, which is forbidden. Waiting for the BE-8 local run.
Proof that rating/ratingCount/soldCount are display only: test `product body has no stock/rating/sold, order status is PATCHed` in features/admin/test/store_admin_test.dart asserts the POST body keys are exactly categoryId,name,brand,description,price,isNew,sizes,colors (+oldPrice/imageUrl when set).
Out-of-scope edits: none. Decision: separate StoreAdminRepository inside features/admin (my question in section 7 is still open for the Architect).
Not verified: no live backend call, no screenshot of the screens, no real device. Product image upload is not offered (URL only, D17). Order list shows no customer names (not in the BE-6 response).

### Evidence T-FE10 (status: DONE-CLAIMED, local run only; the CI job has not run on GitHub)
Commit: see git log (`T-FE10:`)      Branch: mvp/sprint-1
Added: tools/composition_matrix.sh [subsets=5] [seed] (store preset + N random non-empty subsets of the store_* features; for each: dart run tools/compose.dart, flutter pub get, flutter analyze lib/main_generated.dart lib/generated lib/host lib/connectors; restores app/pubspec.yaml, registry and lock on exit; seed printed so a run can be repeated; exit 1 on any failure). CI: new job `composition` in .github/workflows/ci.yml (also in the notify needs).
Local run (seed 7), summary line: `summary: 6/6 combinations OK` (PRESET with 9 composed ids, SUBSET1..5 with 4 to 7 ids; every row OK).
Negative check: with a deliberate bad import (package:nonexistent_pkg) in app/lib/connectors, seed 3 gave `summary: 0/2 combinations OK` with the analyzer error per row; file removed afterwards.
Scope note: analyze targets the generated entry and its host/connectors, not the platform main.dart (it imports packages a subset does not have, FE-5 note).
Not verified: the GitHub job itself (flutter-action version pinned as in the other jobs), subsets with non-store features (D8: only store composes).

### Evidence T-BE4b  (status: DONE-CLAIMED)
Commit: 2a0884a      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> suite 392 tests, 0 failures, 0 errors at HEAD (OldSchemaBootTest 3 tests, all green)
  - local Postgres 16.4: jar a92994e created the old schema (6 categories, 9 products, 9 coupons), then the branch jar booted on it -> health up, no exception
Tables: coupons -> coupons_v2, coupon_uses -> coupon_uses_v2 (old tables stay as orphans, Owner drop list empty)
Tests: OldSchemaBootTest.oldRowsGetTheTemplateAppIdAndTheAppBoots, .oldCouponTablesAreLeftAloneAndNewOnesAreUsed, .oldRowsAppearOnlyUnderTheTemplateApp; SeedDefaultTest.aNewAppStartsEmptyWhileTheTemplateKeepsItsDemoRows
Proof old rows never show in a new app: [live-local PG] store_products/store_categories grouped by app_id -> tpl-store|9, tpl-store|6 only; new app B store/home -> empty lists
Files changed: 4 (+35/-4) in the commit; the new tests are in c126a23
Out-of-scope edits: none
Notes / deviations from spec: none

### Evidence T-BE6  (status: DONE-CLAIMED)
Commit: d3be083      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> suite 392 tests, 0 failures, 0 errors at HEAD
Paging base: 0 (page is 0-based), size default 20, max 100. List body {items,page,size,total}. DELETE 204, create 201, errors {message,code}
DTO lists: CategoryRequest(name, subtitle, position, iconKey, imageUrl); ProductRequest(categoryId, name, price, sizes, colors, ... see storeadmin/presentation); responses Category(id,name,subtitle,productCount,position,iconKey,imageUrl), Product(id,categoryId,name,brand,description,price,oldPrice,rating,ratingCount,soldCount,isNew,sizes,colors,imageUrl), Order(orderId,number,userId,status,placedOn,etaLabel,itemCount,total,couponCode)
AT-5: StoreAdminAcceptanceTest.at5OwnerManagesOnlyHisOwnCatalogAndCustomersSeeIt; TenantIsolationAcceptanceTest.at5AdminCatalogOwnerOnlyAndPerApp
AT-6: StoreAdminAcceptanceTest.at6OrderFlowsFromCustomerToOwnerAndBack; TenantIsolationAcceptanceTest.at6OrderFlow
Validation + 409: StoreAdminAcceptanceTest.validationRejectsBadInputWithTheMessageCodeShape; golden files docs/contracts/store-admin-*.json (9 files, StoreAdminContractFixturesTest)
Files changed: 22 (+965/-17) from 2a0884a to d3be083 (incl. wip 83a44f6)
Out-of-scope edits: none
Notes / deviations from spec: none
- ProductRequest validation (src: StoreAdminService.validateProduct, requireName, requireUrl; test StoreAdminAcceptanceTest): name required, trimmed length 1..120, else 400 INVALID_NAME. price required and > 0, else 400 INVALID_PRICE. oldPrice optional; if sent it must be > 0, else 400 INVALID_PRICE. categoryId must be a category of the same app, else 400 CATEGORY_NOT_FOUND. imageUrl optional (null or blank accepted); if present it must be an http or https link, else 400 INVALID_IMAGE_URL (message today in English: "Image must be an http or https link."; Arabic wording waits for the Architect). The same imageUrl rule applies to CategoryRequest. Goldens docs/contracts/store-admin-product-create.json and store-admin-products-list.json carry imageUrl https://cdn.example.com/runner.png (sha256 in SHA256SUMS: 23086f4a1c7e... and 52956b1c1ac9...).
- Store build with null/empty features: the app template "store" with no features is refused by POST /apps/{userId}/{appId}/build with 400 FEATURES_REQUIRED before any build row or dispatch (commit af9a006, 3 tests). Legacy templates unchanged. This answers the "Frontend note on the real features value" ask for the backend side.
- BE-9 rehearsal (PG 18.7 local, live read-only): 50 tables, 283 rows live = local; old jar before (A) and after (C) the branch migration: the same 88 routes, identical status codes, 0 ERROR. The earlier 500 on store-coupons was a rehearsal artifact (\copy does not advance identity sequences; live coupon_uses_id_seq = 3); runbook updated (e0cc9e1, T-BE-9c).

### Evidence T-BE7  (status: DONE-CLAIMED)
Commit: bbdd2e9      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> suite 392 tests, 0 failures, 0 errors at HEAD
Live path: SeedDefaultTest.emptyDatabaseBootsWithTheTemplateAppAndDemoProductsAndPreviewLists = empty DB, DEFAULT properties (no app.seed.demo, register flag false): tpl-store row exists, demo products (sp-air-runner), preview returns a token that lists them, tpl-made-up -> 404 APP_NOT_FOUND
New app empty: SeedDefaultTest.aNewAppStartsEmptyWhileTheTemplateKeepsItsDemoRows (admin products/categories total 0, store_products of the new app 0, tpl-store > 0)
Seed off: SeedOffTest.noDemoRowsAnywhereButTheTemplateRowExists
Files changed: 9 (+181/-2): apps/data/TemplateAppsInitializer (owner system:templates, 7 store features), 5 seeders gated by app.seed.demo (default true)
Out-of-scope edits: none
Notes / deviations from spec: none

### Evidence T-BE8  (status: DONE-CLAIMED)
Commit: 908ea71 (+ 1d1ae20, 2277c7a, c126a23, f97a9c3)      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> 392 tests, 0 failures, 0 errors (was 380 before BE-8)
  - TenantIsolationAcceptanceTest -> 7 tests (AT-1..7 on real routes); AT-8 = SeedDefaultTest + SeedOffTest
  - E2E-8 curl, local backend on Postgres 16.4 over the old schema -> A login on A 200; A creds on B 401 INVALID_CREDENTIALS; A token on /store/home?appId=B 200 with empty lists; on store-admin/B 403 WRONG_TOKEN_TYPE; on /apps 403; owner on admin 200
  - rollback check: jar a92994e on the migrated schema -> health up, login 200, store/home 200, store-coupons 200, cart add ok, 0 ERROR lines
Files changed: 19 (+558/-10) from 09fc9fd (tests, contracts, JwtSecretGuard +26 in src/main, runbook)
Out-of-scope edits: none. No AT test weakened or removed; the 200-or-201 helper was made strict (only POST /apps expects 200, same as main)
Notes / deviations from spec: JWT guard applies in every profile, not only prod (the live env has no profile set); golden register/login are now on a regular app with appId placeholder 00000000-0000-0000-0000-0000000000a1

### Evidence T-BE-ABI  (status: DONE-CLAIMED)
Commit: 8325615      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - AbiDispatchTest -> 3 tests, 0 failures: noBodyAndEmptyAndMissingMeanArm, validValuesReachTheDispatch, anyOtherValueIs400AndNeverDispatches (the 400-on-wrong-abi test)
  - mvn -q test (at ecd784e) -> 400 tests, 0 failures, 0 errors
  - live, staging Codespace: dispatch with abi=emulator ran with ABI=emulator in the job log; the Owner's latest build (run 46165166684) ran with ABI=universal
Files changed: 9 (+157/-9): AppsController, AppsService, AppBuild, AppBuildJpaEntity, BuildsRepositoryImpl, GithubActionsClient, GithubActionsHttpClient, AbiDispatchTest, docs/AGENT_TASKS.md
Out-of-scope edits: docs/AGENT_TASKS.md sync only. No AT- or E2E- test touched.
Notes / deviations from spec: none. Not verified: a real device run of the emulator or universal APK.

### Evidence T-BE-STORENAME  (status: DONE-CLAIMED)
Commit: ecd784e      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - mvn -q test -> 400 tests, 0 failures, 0 errors (includes one new test for the fallback name)
  - live, staging Codespace at ecd784e: /store/home returned the Owner's app name for his app and the template row name for tpl-store
Files changed: StoreService, StoreNamePort (new), AppsStoreNameAdapter (new), AppsRepository, AppsRepositoryImpl, StoreBeansConfig, StoreServiceTest, StoreControllerTest, ...
Out-of-scope edits: none. Two assertions changed by design (the old demo name); no AT- or E2E- test skipped or weakened.
Notes / deviations from spec: a blank or unknown app name falls back to a generic Arabic word for "the store". Cleanup: one diagnostic app user deleted from the Owner's app with the Owner's approval (rowCount 1).

### Evidence T-LIVE1  (status: DONE-CLAIMED)
Commit: c524cf8      Branch: mvp/sprint-1 (main via PR #7, merge 7bde533)
Commands run + result (counts, not logs):
  - flutter test (app) -> 386 tests, 0 failures; flutter analyze -> 0 issues; tools/check_rules.sh -> OK
  - app/test/generated_home_loads_catalog_test.dart: FAILS before the fix (home calls 0), passes after
Files changed: app/lib/host/generated_app.dart (+5 -1: ensureCatalogLoaded after sign-in), app/test/generated_home_loads_catalog_test.dart (new)
Out-of-scope edits: none
Notes: cause = generated host never asked for the store catalog, so the home tab spun forever. Not run on a device or a rebuilt APK; the Owner has to confirm.

### Evidence T-LIVE2  (status: DONE-CLAIMED)
Commit: 61c9a48      Branch: mvp/sprint-1 (main via PR #8, merge 2c8652a)
Commands run + result (counts, not logs):
  - flutter test (app) -> 389 tests, 0 failures; flutter analyze -> 0 issues; check_rules.sh -> OK; features/admin 38, features/auth 34 (run on this change set)
  - app/test/generated_more_tab_test.dart (3 cases: entries filtered by routes; all 7 reachable with the Owner's 12 features; no tab when nothing to list)
Files changed: app/lib/shell/more_screen.dart (new), app/lib/shell/preview_shell.dart (+3), app/lib/host/generated_app.dart, app/test/generated_more_tab_test.dart (new)
Out-of-scope edits: none
Notes: the Owner's app 6de21f7b has 12 features; settings, notifications, coupons, favorites, support, payment and theme_mode had routes but no entry point. The new "المزيد" tab lists the composed ones. The preview in main.dart does not show the tab (deferred). Layout render checked (390x800); the Arabic text was not checked in the render (test font), only by the tests. Not run on a device.

### Evidence T-E2E-8  (status: DONE-CLAIMED, live staging ecd784e, status codes only, 2026-11-28 19:38)
  - A = a tpl-store preview user, B = the Owner's app 6de21f7b. A has no password, so "A credentials" is the A email with a wrong password: login on B -> 401 INVALID_CREDENTIALS
  - A token on GET /store/home?appId=B -> 200 (bodies not compared; the unit AT-1 and BE-8 cover content)
  - A token on /store-admin/B/products -> 403 WRONG_TOKEN_TYPE; A token on /apps/{A userId} -> 403 WRONG_TOKEN_TYPE
  - No token on /store-admin/B/products -> 401. No live write was made (no register, no delete)
  - Content check (19:51, read-only): with A's token, /store/home?appId=B (the Owner's app) -> 200, 3094 bytes, storeName "Store template", 11 ids; /store/home?appId=tpl-store with the same token -> 200, 3094 bytes, same storeName and id count. So appId comes from the token (D3): B's own content never returns to A. (md5 of the two bodies differs; the difference was not inspected.)

### Evidence T-LIVE3  (status: DONE-CLAIMED)
Commit: a360836      Branch: mvp/sprint-1 (main via PR #9, merge 71ad3a0)
Commands run + result (counts, not logs):
  - flutter test (app) -> 392 tests, 0 failures; flutter analyze -> 0 issues; check_rules.sh -> OK
  - app/test/generated_theme_test.dart (3 cases): 2 fail before the fix (saved choice not applied, Settings picker no effect), the third guards that Settings does not override theme_mode
Files changed: app/lib/host/generated_app.dart (announce() at start; Settings picker sets MidnightThemeConfig.light when theme_mode is absent), app/test/generated_theme_test.dart (new)
Out-of-scope edits: none
Notes: themeMode: light ? dark is intentional (the Midnight tokens draw light and dark). features/admin and features/auth were not re-run on this commit (no change under features/). Not run on a device.

### Evidence T-R2-HON  (status: DONE-CLAIMED)
Commit: cbb7e85      Branch: mvp/r2-hon (main via PR #11, merge 5590924)
Commands run + result (counts, not logs):
  - flutter test (app) -> 392 tests, 0 failures; features/store_payment 10, features/store_cart 16 -> 0 failures
  - flutter analyze (app, features/store_payment) -> 0 issues; tools/check_rules.sh -> OK
  - generated_more_tab_test: the 6 remaining entries still reachable; more_/store-payment and "طرق الدفع" absent
  - CI green (run 46170715392 on cbb7e85, before the merge)
Files changed: app/lib/shell/more_screen.dart (-1 entry), store_payment_screen.dart (lock/"مشفر وآمن" line removed, installments subtitle "خطط تقسيط"), store_payment_config.dart (comment), 2 tests
Out-of-scope edits: none (cart, orders, checkout, composition untouched)
Notes: route /store-payment is still composed but has no entry point. "تم الدفع بنجاح" remains in the unreachable payment screen and in order_detail for delivered orders (order state). Not run on a device.

### Evidence T-R2-PREVIEW  (status: DONE-CLAIMED)
Commit: a63566b45799c432c18fae4d6dec0369e7667b0a (frontend main, PR #13 merge). CI run 46174675465 green.
  - Published to Cloudflare Pages app-builder-demo at 2026-11-28 20:24 [live]: version.txt = a63566b, main.dart.js md5 = 6aed43c535b36da159a6bf2a6e298366, zip md5 = 950c7de74fdc9abd25f4633c9e94f577.
  - Behavior: the web asks preview for tpl-store always (wizard and the app's "معاينة التطبيق" button), with the Arabic honesty text that it is template demo data.
  - E2E-10 re-test: the Owner reported (relayed by the coordinator, 2026-11-29 01:39) that it works after the Worker. Not reviewed by the Architect. The row E2E-10 in Section 8 stays as the Architect wrote it.
Out-of-scope edits: none known. No backend deploy.

### Evidence T-R2-PREVIEW-2  (status: DONE-CLAIMED)
Commit: 3648c68 (frontend main, PR #15). CI run 46198743499.
  - The frontend agent reported a live check through the Worker: 11 of 11 requests returned 200 [live, relayed by the coordinator, not re-run by the backend agent].
Out-of-scope edits: none known.

### Evidence R2-UX phone frame and back button  (status: DONE-CLAIMED, requested by the Owner)
Commit: c723e9e (frontend main, PR #16). CI run 46201582131. Architect update 2 (relayed 2026-11-29 01:59): exception R2-UX, like the APK type picker; status stays DONE-CLAIMED until this block is in.
  - Published to Cloudflare Pages app-builder-demo at 2026-11-29 01:36 by the backend agent [live]: version.txt = c723e9e, main.dart.js md5 = 14678080e56c8570357bbb87605b51b2. Zip md5: not recorded.
  - The frontend agent reported a live check at 01:39 with the cloud browser: phone frame, snackbar inside the frame, back to home inside the preview [relayed].
  - The temporary Cloudflare Pages token used for the deploy was deleted from the dashboard and shredded.

### Evidence tpl-store seed  (status: DONE-CLAIMED, data only, app id tpl-store only)
Done 2026-11-29 01:36-01:48 by direct idempotent writes to the live Neon DB, with the coordinator's go. No code change, no redeploy, no restart. App ids touched: tpl-store only. Snapshot ~/secure/db-snapshot-20261128-1535 untouched.
  - store_categories: 6 rows got image_url (Unsplash). store_products: 9 existing rows got image_url.
  - store_products: 7 rows inserted: sp-denim-jeans, sp-red-handbag, sp-city-backpack, sp-chic-crossbag, sp-phone-x, sp-phone-ultra, sp-smart-watch.
  - Cart: 2 entries for the preview user au_be9be227-fb81-40df-8376-7e1053a28f1e. Orders SH-3101 DELIVERED, SH-3102 ON_THE_WAY, SH-3103 PREPARING with lines and steps.
  - Check through the Worker with a preview token: GET store categories and products 200, every category and product has imageUrl [live].
  - Update 2026-11-29 02:23 [live, through the Worker, preview token]: GET store-orders list for the preview user returns the seeded orders SH-3101, SH-3102, SH-3103 (and the older SO-1001, SO-1002) with `productImageUrls`; the order detail SH-3102 has imageUrl on both lines. The earlier WRONG_TOKEN_TYPE note was about the cart/other routes and was not re-checked; cart screen: not re-checked in this update.
  - Banner row for tpl-store added 2026-11-29 02:23 by direct upsert in the Neon SQL editor (table store_banners, created by Hibernate at boot): image Unsplash photo-1483985988355-763728e1935b (200, access-control-allow-origin *, viewed), title "تخفيضات نهاية الموسم", subtitle "لحد ٥٠٪ على تشكيلة الشتا", ctaLabel "تسوّق دلوقتي". Mistake, fixed: pressing Run in the Neon editor first executed Neon's sample script, which created the demo table playing_with_neon (10 rows) in the app DB; it was dropped within the same minute (DROP TABLE IF EXISTS). No app table was touched.
  - Not done: restaurant and reservations template data. productCount values of categories are unchanged (124 and so on). Electronics has 1 product. Images are external Unsplash URLs.

### Evidence T-ORDERS-IMG productImageUrls on the store-orders list  (status: DONE-CLAIMED, Owner request, recorded)
Commits on mvp/sprint-1: 25215d0a55 (DTO), 822547843f (controller, images via the existing mediaOf so old orders work), test-only 3703a983564ef73e8f6584413a83a2ad44abe3fd.
  - Test: StoreOrdersControllerTest.theOrdersListCarriesOneImageUrlPerProductIdEvenWhenNoneIsStored. After a real checkout of 3 products: productIds has 3 entries, productImageUrls has 3, the first is null (no stored image, the old-order case).
  - Fails before, passes after [local JDK 17]: with StoreOrdersController and StoreOrdersResponse reverted, the class gives 5 tests, 1 failure: No value at JSON path $.orders[0].productImageUrls.length(). With the feature it passes.
  - Count at HEAD: see the banner block (404 after the banner test; 401 right after this test, 0 failures). Run in four package groups because one full run exceeds the sandbox time limit.
  - Live [Worker, preview token, 02:23]: every order in the list has productImageUrls with the same length as productIds, non-null for the seeded rows.
  - The running jar is unchanged (built from 373ac9e, code 02ba3ec, 02:12:43). HEAD has test-only commits and docs on top. No rebuild, redeploy or restart.
Out-of-scope edits: none.

### Evidence R2-UX banner on store/home  (status: DONE-CLAIMED, exception R2-UX, Owner request)
Owner request: his 01:54 message (the banner data will be loaded through the dashboard) and his 02:01 message (execute it and record that the Owner requested it), relayed by the coordinator; the Owner confirmed it to the Architect (SYNC update 6).
Commits on mvp/sprint-1: a0fecc80c1, 48c10efcd3, 60d103a2c0, 878cdbd01b, 36a151a72b, 04f9a67b6a, 5d20b479c0, 02ba3ecd1c (banner), and test-only cd3957716f5608fc7a9ad8f8fb8ac714eb2feb42.
  - Tests (StoreBannerTest, 3): theTemplateStoreHomeReturnsItsBannerObject; anAppWithoutABannerGetsAHomeWithoutOneAndNoError (200, no banner, no 500); aBannerOfOneAppNeverAppearsInAnotherApp (appId from the token). Passed [local JDK 17].
  - Count at HEAD: 404 tests, 0 failures (102 + 130 + 82 + 90, four package groups).
  - Table store_banners: app_id is the primary key (NOT NULL, indexed), one row per app; lookup is findById(appId) with the appId from the token (D5).
  - Gate: @RequiresFeature("store_catalog") on StoreController (D15); /api/v1/store/** is APP-ONLY (D16), so a platform token gets 403 WRONG_TOKEN_TYPE.
  - Live [Worker, preview token, 02:23 and 02:46]: store/home returns the banner object for tpl-store.
  - Frontend [relayed, verified from source by the frontend lane]: features/store_catalog/test/data/store_dto_test.dart "home banner parses from the dashboard fields" and "home without a banner (or with an empty imageUrl) has none"; render test in store_screens_test.dart "a dashboard banner renders its title and button instead of the built-in offer". Suite 32 passing on c24c893.
  - The running jar is unchanged (373ac9e). No rebuild, redeploy or restart. The dashboard write path for the banner is not built (Section 9 P1).
Out-of-scope edits: none.
