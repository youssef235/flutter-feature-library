# AGENT_TASKS.md — Binaa MVP sprint: store template, end to end

Last updated: 2026-11-29 03:40 by backend agent (Architect SYNC update 13 recorded: rule 1 Phase 2 amendment)

- **Owner:** Youssef. **Architect and reviewer:** Claude (never edits code, only specs and verifies). **Executors:** the AI agents reading this file.
- **Created:** 2026-11-28. **Target:** 3 days. **Scope:** ONE template (`store`) works end to end as a real client app. Nothing else.
- This file is the only channel between Architect and agents. Keep it current. Write in English.

---

## 0. Read first

1. Read Section 10 of this file (engineering law). `docs/feature-checklist.md` never existed in git; Section 10 replaces it.
2. Read sections 1 to 4 of this file before touching code.
3. Two repos: **frontend/library** (`flutter-feature-library`) and **backend** (`app-builder-backend`). Each task says which.
4. After Phase 1 (this file) is closed, work continues with `docs/PLATFORM_VISION.md` (Phase 2, Feature-First platform). That file is reference only until the Architect writes `PHASE 1 CLOSED` in Section 8. Do not start Phase 2 work before that line exists.

## 1. Protocol (binding)

**Statuses:** `TODO` → `IN_PROGRESS` → `DONE-CLAIMED` (agent) → `VERIFIED` or `REJECTED: <reason>` (Architect only). Also `BLOCKED: <question>`.

**Rules**

1. Agents set at most `DONE-CLAIMED`. **Only the Architect sets `VERIFIED`.** Never mark VERIFIED yourself.
   In Phase 2, SMALL tasks may be marked 'VERIFIED (pre-approved)' by the coordinator per PHASE2_TASKS.md Section 0. BIG tasks: only the Architect sets VERIFIED.
2. A task is `DONE-CLAIMED` only when every acceptance line passes and its **Evidence block** (section 6) is filled with real output. No evidence, no claim.
3. **Never edit, skip, `@Disabled`, or weaken an acceptance test** (anything marked `AT-` or `E2E-`) to make it pass. If a test is wrong, put the question in section 7 and mark `BLOCKED`.
4. Do not touch files outside the task's scope. If you must, list them under "Out-of-scope edits" in the evidence with the reason.
5. Never guess. When the code contradicts this spec or a decision is missing, write it in section 7 and continue with another task.
6. **Evidence must be compact** (the Architect has limited context): test counts and failures, not full logs; at most 40 lines per task; large output goes to `docs/evidence/<task-id>.txt` and only the path plus a 5-line summary goes here. Never paste secrets, tokens, passwords, or env values.
7. **Branches and releases:** work on branch `mvp/sprint-1` in both repos. **No push to `main` and no backend deploy** until the Architect marks the release gate (R1) open. The backend deploy quota is 5 per 12 hours; this sprint may use at most 2.
8. One commit per task, message `T-<id>: <summary>`. Record the commit sha in the evidence.
9. Style and law: follow Section 10 of this file (layers, ports, `OwnershipGuard`, no feature imports, honest UI text, zero cost).
10. Update this file at the end of every work session: statuses, evidence, questions. Do not delete earlier evidence.

## 2. Goal and the final acceptance run (E2E)

Binaa is an MVP only if the owner can do this on a **real phone** against the **live** services, with data isolated per app:

| ID | Step | Pass condition |
|---|---|---|
| E2E-1 | Owner signs in to the platform web, creates a store app from the wizard, selecting store features **without** `store_coupons`. | App exists, chosen features saved. |
| E2E-2 | Owner opens "Manage store" and adds 2 categories and 3 products (image URLs). | Items saved and listed. |
| E2E-3 | Owner builds the APK and downloads it. | Build `SUCCESS`, APK downloads. |
| E2E-4 | Install on phone. | Own name and package id. Login screen shows the app name. No builder screens reachable. |
| E2E-5 | Register as a customer in the app. | Sees exactly the 3 owner products. No demo products. |
| E2E-6 | Add to cart and check out. | Order is created. |
| E2E-7 | Owner sees the order in admin, changes its status. | Customer sees the new status in the app. |
| E2E-8 | Create app B. Using customer A's credentials and token against app B (curl). | Login fails; A's token never returns B data. |
| E2E-9 | Coupons: not selected for this app. | No coupons entry in the UI and API returns `403 FEATURE_NOT_ENABLED`. |
| E2E-10 | Platform wizard preview of the store template. | Still works (demo content). |

## 3. Architecture decisions (binding for this sprint)

- **D1 Two identity pools.** `users` = platform owners (unchanged). New `app_users` = customers of one generated app. They never mix.
- **D2 Token claims.** JWT gets `typ` (`platform` | `app`) and, for app tokens, `appId`. Tokens without `typ` (already issued) are treated as `platform`. The principal stays a `String userId` so existing controllers keep working; tenant data goes in `Authentication.details` as `TenantDetails(typ, appId)`, read through a helper `TenantContext`.
- **D3 appId source.** For app-scoped routes the `appId` comes **only from the verified token**, never from body, path, or header. For owner admin routes the `appId` is in the path and the caller must be that app's owner (platform token).
- **D4 Domain stays Spring-free.** Controllers read `TenantContext` and pass `appId` as an explicit parameter to services and repositories.
- **D5 Isolation in the DB.** Every app-scoped table has `app_id` (NOT NULL, indexed). Every repository method filters by it. Unique constraints include `app_id` (for example `(app_id, email)`). Ids of `app_users` are globally unique and prefixed `au_` so they cannot collide with platform user ids.
- **D6 Demo data.** The store tables contain demo seed data only, so the owner may approve dropping them. No Flyway in this sprint (backlog P1). Demo content lives only under reserved template app ids (`tpl-store`) and only when `app.seed.demo=true`. A newly created app starts **empty**.
- **D7 Feature gating.** A port `EnabledFeaturesPort` (domain side, in a `common` package) with an adapter in the apps module reads the components chosen for the app. Controllers call `FeatureGate.require(appId, "<feature id>")`, which throws `403` with code `FEATURE_NOT_ENABLED`.
- **D8 Composition scope.** Only template `store` uses composition this sprint. `docs/composition-supported.json` lists supported templates (`["store"]`). Other templates keep the legacy build path (`main.dart`).
- **D9 Generated app.** Built from `app/lib/main_generated.dart` plus a generated registry. It must **not** import builder code (`apps_store`, `apps_api`, `components_screen`, `home_screen`, `preview_shell`, `version_guard`, or anything that pulls them in).
- **D10 Preview.** The platform wizard preview of the store template signs in an anonymous customer of the reserved app `tpl-store` (endpoint `preview`, template apps only), swaps the bearer token for the preview, and restores the owner's token on exit.
- **D11 Images.** URL entry only (zero cost, no uploads).
- **D14 Auth mode (Architect, 2026-11-28).** `BANNA_AUTH_MODE` stays an optional dart-define, default `platform`, for the legacy path (restaurant, booking) and the platform app only. The GENERATED store app must not depend on it: FE-5 `main_generated.dart` hardcodes app mode and fails fast with a clear error if `BANNA_APP_ID` is empty; FE-6 `build-apk.yml` passes `BANNA_AUTH_MODE=app` explicitly for composed templates, with a test or check that a store build never resolves to platform mode.
- **D12 Route prefixes.** New routes use `/api/v1/app-auth/...` and `/api/v1/store-admin/...` to avoid collisions with the existing owner routes under `/api/v1/apps/{userId}/...`. Verify there is no collision.
- **D17 BE-6 contract resolutions (Architect, 2026-11-28, from the admin-api-contract diff).** 1. List endpoints return {items, page, size, total} with ?page&size, as in the contract. Document the paging base (0 or 1) in the BE-6 evidence; FE-8 reads it from there. 2. Images are http(s) URLs only (D11). Ignore the contract's media upload and IMAGE_NOT_ALLOWED. 3. Owner only: no APP_PLATFORM_ADMIN_USER_IDS. 4. Error body stays {message, code}; no "fields". 5. DTOs mirror the existing Store* entity fields; list them. No new columns beyond what BE-4 added. Ids of categories and products are server-generated and globally unique (BE-4 keeps global primary keys). 6. DELETE returns 204. Orders endpoints and PATCH status exactly as in section 4. Note: BE-6 stays IN_PROGRESS until BE-4 is VERIFIED.
- **D18 BE-7 amendment (Architect, 2026-11-28, binding; replaces the production-default part of D6).** The tpl-store template app row is ALWAYS ensured at startup (idempotent), not flag-guarded, because the platform preview (E2E-10) needs it on the live backend. `app.seed.demo` controls only the demo CONTENT, default TRUE (so the deploy needs no env change). Demo content is written only under tpl-* ids, never under any other app. A newly created app always starts empty. AT-8 stays: with the flag false there are no demo rows anywhere; with it true only tpl-* has them; a fresh non-template app has none either way. BE-7 must also test the live path: the backend booting on an empty database with default properties has tpl-store with demo products, and preview for tpl-store returns a token that can list them.
- **D13 Shared tables (Architect, 2026-11-28).** favorites, payments, support are shared with the restaurant: no app_id column; app tokens pass through the gate (store_favorites, store_payment, store_support) + OwnershipGuard; platform tokens behave as today. coupons and coupon_uses get app_id.
- **D15 Feature gate (Architect, 2026-11-28).** The APP-ONLY list may stay empty only until BE-4, then must be filled (no R1 with it empty). @RequiresFeature + interceptor is accepted if: the feature is declared on every store controller/method, appId comes only from the token, it fails closed with a reflection test (any store controller method without @RequiresFeature or an explicit @NoFeatureGate with a reason fails the build), and the annotation lives in common/presentation.
- **D16 App tokens are allow-listed (Architect, 2026-11-28).** Only APP-ONLY, BOTH and open routes; every other route (restaurant, booking, unclassified, future modules) returns 403 WRONG_TOKEN_TYPE for app tokens. Platform tokens keep today's behaviour on non-app routes.

Route classes (document the final table in the evidence of BE-3): **PLATFORM-ONLY** (`auth`, `apps`, builds, signing, `store-admin`), **APP-ONLY** (store catalog, store cart, store orders, store payment, store favorites, store coupons, store support, as applicable), **BOTH** (profile, settings, notifications). Restaurant and booking routes are unchanged this sprint (platform tokens as today).

## 4. API contract (both lanes build against this)

Success shapes mirror the existing auth responses; add `appId` to app responses. Error bodies use the existing `{message, code}` shape.

```
POST /api/v1/app-auth/{appId}/register   {email, password, displayName}  -> 201 AuthResponse(+appId, token typ=app)
POST /api/v1/app-auth/{appId}/login      {email, password}               -> 200 AuthResponse(+appId)
POST /api/v1/app-auth/{appId}/preview    {}                              -> 200 AuthResponse   (only appId starting with "tpl-")
   errors: APP_NOT_FOUND 404, existing auth codes unchanged (email taken, invalid credentials)

# Existing store routes keep their paths; appId comes from the token.
# Platform token on APP-ONLY route -> 403.   App token on PLATFORM-ONLY route -> 403.

# Owner admin (platform token, caller must own appId, else 403)
GET/POST          /api/v1/store-admin/{appId}/categories
PUT/DELETE        /api/v1/store-admin/{appId}/categories/{id}
GET/POST          /api/v1/store-admin/{appId}/products
PUT/DELETE        /api/v1/store-admin/{appId}/products/{id}
GET               /api/v1/store-admin/{appId}/orders
PATCH             /api/v1/store-admin/{appId}/orders/{orderId}/status   {status}
   DTOs mirror the existing StoreCategory / StoreProduct / StoreOrder fields (list them in BE-6 evidence).

# Gate error
403 {"message": "...", "code": "FEATURE_NOT_ENABLED"}
```

---

## 5. Tasks

Priority: **P0** blocks the MVP. **P1** may be cut by the Architect if time runs out. Each lane works in parallel; dependencies are listed.

### Discovery (day 1, first; report in section 7 before dependent tasks start)

**D-BE0 (backend, P0) — Backend map.**
Report, max 60 lines: (a) for each store feature (`store_catalog`, `store_cart`, `store_payment`, `store_orders`, `store_favorites`, `store_coupons`, `store_support`) and shared ones (`auth`, `profile`, `settings`, `notifications`), the exact backend routes its Flutter repository calls and the module that serves them; (b) which of them have **no** backend (we know `store_favorites`, `store_support`, `admin` have no obvious module); (c) how `UserApp` stores the selected components and the template; (d) the route patterns of `AppsController` (collision check for D12); (e) the format of platform user ids.
Acceptance: report exists and every claim cites a file path.

**D-FE0 (frontend, P0) — Frontend map.**
Report, max 60 lines: (a) every wiring block in `main.dart` that involves store or core features (event, handler, line range); (b) what `features/admin` covers and which endpoints it calls; (c) `previewTabs['store']`, `PreviewShell`, `ComponentsScreen`, and where the wizard keeps the selected components; (d) how `SpringBootAuthRepository` builds its paths; (e) the store feature classes and repository constructors (for the registry factory table).
Acceptance: report exists with file paths and line ranges.

### Backend lane (branch `mvp/sprint-1`)

**BE-1 (P0) — Tenant core.** Depends: D-BE0.
Scope: JWT issuer/verifier (`typ`, `appId` claims; legacy tokens = `platform`), `JwtAuthenticationFilter` sets `TenantDetails`, `TenantContext` helper, route-class enforcement (platform token on APP-ONLY → 403, app token on PLATFORM-ONLY → 403).
Acceptance: `mvn -q test` passes with count ≥ previous + new tests. New tests cover: platform token claims, app token claims, legacy token treated as platform, filter populates details, both 403 directions.

**BE-2 (P0) — App users and app auth.** Depends: BE-1.
Scope: table `app_users` (`au_` ids, unique `(app_id, lower(email))`), domain/data/presentation per module law, endpoints from section 4, `SecurityConfig` permits only `/api/v1/app-auth/**`, app must exist (or be a `tpl-` template app), BCrypt via the existing `PasswordHasher`, `preview` only for `tpl-` ids.
Acceptance: tests for register, login, wrong password, duplicate email in the same app (409/400 per existing codes), **same email in apps A and B creates two users**, unknown app 404, `preview` on a non-template app rejected.

**BE-3 (P0) — Feature gate.** Depends: BE-1, D-BE0.
Scope: `EnabledFeaturesPort` + adapter, `FeatureGate`, gate every store controller by feature id, document the route-class table.
Acceptance: `AT-4` (section 5.1) passes; table of routes → class → required feature in the evidence.

**BE-4 (P0) — Scope the store modules.** Depends: BE-1, BE-3.
Scope: add `app_id` to entities of the store modules (`store`, `storecart`, `storeorders`, payments used by the store, `StoreCouponsController` data) and to reviews; filter every repository method; services and controllers take `appId` from `TenantContext`; unique constraints with `app_id`; indexes. List the tables the owner must drop.
Acceptance: `AT-1`, `AT-2`, `AT-7` pass; all previous store tests updated to use app tokens (add `SecurityTestSupport.registerAppUser(mvc, appId, prefix)`), none removed.

**BE-5 (P0) — Core modules for app users.** Depends: BE-2, BE-4.
Scope: `profile`, `settings`, `notifications` (and `support` if D-BE0 says the store uses it) accept app tokens; `ProfileIdentitySource` resolves identity from `app_users` as well as `users`; per-user data stays keyed by the globally unique user id.
Acceptance: tests with an app token for each module (200 on own id, 403 on another id); platform behaviour unchanged.

**BE-6 (P0) — Store admin API.** Depends: BE-4.
Scope: endpoints from section 4, owner check (caller owns `appId` via the apps module through a port), validation (non-blank names, price > 0, URL format for images), order status update with allowed transitions from the existing `StoreOrderStatus`, `store-admin` is PLATFORM-ONLY.
Acceptance: `AT-5`, `AT-6` pass; DTO field lists in the evidence.

**BE-7 (P0) — Seeds and template apps.** Depends: BE-4.
Scope (matches D18): startup ALWAYS ensures the `tpl-store` template app row (idempotent, not flag-guarded); the demo seeders write only under `tpl-*` ids, plus the shared `_shared` namespace (4 demo restaurant coupon rows, not reachable from a store app), and only when `app.seed.demo=true` (default TRUE, so the deploy needs no env change); a created app always starts empty.
Acceptance: seed on (template app has demo products, a fresh app has none); seed off (no demo rows anywhere, the `tpl-store` row still exists); live path: the backend booting on an empty database with default properties has `tpl-store` with demo products, and preview for `tpl-store` returns a token that can list them.

**BE-8 (P0) — Acceptance suite and full run.** Depends: BE-1..7.
Scope: consolidate `AT-1..AT-8` in `TenantIsolationAcceptanceTest`. Run the whole suite. Run the backend **locally** and execute the `E2E-8` curl checks against it.
Acceptance: `mvn -q test` all green (state total and failures); local curl outputs summarized in the evidence.

### Frontend lane (branch `mvp/sprint-1`)

**FE-1 (P0) — Core connector.** Depends: D-FE0.
Scope: extract core wiring from `main.dart` into `app/lib/connectors/core_connector.dart`: bearer token stamping on sign-in and sign-out, session-expired sign-out, profile forwarding, settings → theme/locale, theme_mode announce, profile sign-out. Callbacks are passed in for anything that touches widget state. No behaviour change.
Acceptance: `flutter analyze` zero issues in `app`; `flutter test` in `app` ≥ 340 passing; `tools/check_rules.sh` OK.

**FE-2 (P0) — Store connectors.** Depends: D-FE0.
Scope: move every store wiring block into `app/lib/connectors/store_connector.dart` (and any shared lazy-load group logic for `store`). Each connector declares `requires`; a missing partner is ignored without a crash. No behaviour change.
Acceptance: same three checks as FE-1, plus a unit test that the connector does nothing and does not throw when `store_cart` is absent.

**FE-3 (P0) — Shared shell and generated home.** Depends: D-FE0.
Scope: move `PreviewShell` and `previewTabs` out of builder code into a neutral `app/lib/shell/` so the generated app can use them as its bottom-navigation home; the generated home is the store shell, not `ComponentsScreen`. Platform behaviour unchanged.
Acceptance: analyze and tests green; a widget test shows the shell lists only tabs whose routes exist in the registered features.

**FE-4 (P0) — App-user auth in the host.** Depends: D-FE0, contract (BE-2 not required to start).
Scope: auth repository gets a configurable base path (default `/auth` for the platform; `/app-auth/{appId}` for generated apps, with `appId` from `BANNA_APP_ID`), keeping the sign-up and sign-in UI.
Acceptance: unit tests for both path modes; platform tests untouched.

**FE-5 (P0) — Composition tool and generated entry.** Depends: FE-1, FE-2, FE-3, FE-4.
Scope: `tools/compose.dart` reads `docs/feature-dependencies.json` (resolves `requires` with `auto_add`), a factory table `docs/feature-factories.json` (feature id → import, class, repository class, constructor args, group), and writes between `# BEGIN FEATURES` / `# END FEATURES` markers in `app/pubspec.yaml` and generates `app/lib/generated/registry.g.dart`. `main_generated.dart` is a small host using the registry, the core connector, and the connectors whose `requires` are satisfied. It must not import builder code (D9).
Acceptance: for the store preset, generated `pubspec` contains only store, core, and shared packages; `flutter analyze` zero; `flutter build apk --debug -t lib/main_generated.dart` succeeds locally; `tools/check_rules.sh` gains a check that `main_generated.dart` and `registry.g.dart` do not import the forbidden builder files (show it failing on a deliberate bad import, then passing).

**FE-6 (P0) — Build workflow.** Depends: FE-5.
Scope: `build-apk.yml` runs `compose.dart` when the template is in `docs/composition-supported.json`, builds with `-t lib/main_generated.dart`, otherwise uses the legacy path; accepts an optional `library_ref` input and records the commit sha in the release notes; stop passing a restaurant id for store; add the sha-suffix to the package id in `gen_app.sh`; build with `--target-platform android-arm,android-arm64`. Inputs still reach the shell only through env vars.
Acceptance: dispatch the workflow on branch `mvp/sprint-1` with a store feature list: run succeeds, APK downloaded; show `unzip -l`/`aapt`-style evidence that the package id and label are correct and give the APK size; dispatch a restaurant build and show it still succeeds via the legacy path.

**FE-7 (P0) — Platform preview via app-user session.** Depends: FE-4, BE-2.
Scope: before opening the store template preview, call `preview` for `tpl-store`, swap the bearer token, restore the owner's token on exit (reuse the `withPreviewTheme` hook pattern).
Acceptance: widget/unit tests for token swap and restore (including on error); local run against the local backend shows the store preview loading demo products (screenshot path in the evidence).

**FE-8 (P0) — Owner store admin UI.** Depends: D-FE0, contract.
Scope: in the platform app, the app page gets "Manage store" for apps whose template is `store`: categories, products (name, price, description, image URLs, stock, any fields the existing domain has), orders list with status change. Use `features/admin` if it fits; otherwise extend it following the law. Admin calls use the owner's platform token and `/store-admin/{appId}/...`. Arabic texts via existing patterns, honest empty and error states.
Acceptance: widget tests with the in-memory API for add, edit, delete, status change, and error states; analyze zero.

**FE-9 (P0) — Wizard and app page.** Depends: FE-8.
Scope: the wizard sends the selected features; remove hard-coded restaurant values from the generated path (`BANNA_RESTAURANT_ID` default, "مطعم الشرق" in checkout stays only in the restaurant template and is moved behind that template's config); generated app texts come from `BuildConfig`/backend.
Acceptance: tests; a grep (command in the evidence) shows no store-template code path reading `rest-sharq` or the restaurant name.

**FE-10 (P1) — Composition CI check.** Depends: FE-5.
Scope: a script that composes the store preset plus 5 random valid subsets and runs `flutter analyze` on each; wire into the existing gate.
Acceptance: output summary of all combinations.

### Release and final run

**R1 (Architect opens the gate) — Coordinated release.** Preconditions: all P0 `VERIFIED`. Steps owned by the Owner and agents together: (1) owner approves dropping the listed demo tables, (2) merge backend branch, one deploy, (3) merge library branch, publish web, (4) verify with live smoke (`health`, login, a store call with an app token).
Acceptance: smoke outputs in the evidence; the web bundle md5 matches the sent one.

**E2E (Owner on phone) — run section 2.** The Owner reports pass/fail per row to the Architect with screenshots for E2E-4, 5, 7.

**R2 — Fixes.** Only from failed E2E rows, one task per failure, at most one backend deploy.

---

### 5.1 Acceptance tests (agents implement exactly; Architect reviews the test file content)

- **AT-1 Isolation:** customer of app A (token tA) lists store products of A and sees only A's rows; there is no request with tA that returns B's rows; `appId` in a body or query is ignored.
- **AT-2 Same email, two apps:** the same email registers in A and B as different users with different ids; login on B with A's password for a user registered only on A fails.
- **AT-3 Token classes:** platform token on APP-ONLY route → 403; app token on PLATFORM-ONLY route (apps, builds, store-admin) → 403; legacy token without `typ` works as platform.
- **AT-4 Gate:** app created without `store_coupons`: coupons route → 403 `FEATURE_NOT_ENABLED`; app with it → 200.
- **AT-5 Admin:** owner of A creates a product in A (201); owner of B calls A's admin routes → 403; the product appears in A's catalog for A's customers and never for B's.
- **AT-6 Orders:** customer of A checks out; owner of A sees the order in admin and changes its status; the customer reads the new status; owner of B sees nothing.
- **AT-7 Ownership kept:** a customer token with another user's id in the path → 403 on every store route.
- **AT-8 Seeds:** with `app.seed.demo=false` no demo rows exist; a new app starts empty; `tpl-store` has demo rows only when the flag is true.

---

## 6. Evidence block (copy per task, keep it short)

```
### Evidence T-<id>  (status: DONE-CLAIMED)
Commit: <sha>      Branch: mvp/sprint-1
Commands run + result (counts, not logs):
  - <command> -> <e.g. 372 tests, 0 failures>
Files changed: <git diff --stat summary>
Out-of-scope edits: <none | list + reason>
Notes / deviations from spec: <none | list>
Large output at: docs/evidence/<id>.txt
```

### Evidence T-FE1  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE2  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE2 review fixes  (status: DONE-CLAIMED, supersedes the counts above)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE4  (status: DONE-CLAIMED, re-confirmed after the FE-2 fix)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE3  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### T-FE5 (DONE-CLAIMED)
- compose: tools/compose.dart + docs/feature-factories.json (data) -> app/lib/generated/registry.g.dart; Connector interface (id, requires, mount); core and store mounted per requires.
- main_generated.dart: app auth mode hardcoded (D14), fails fast on empty BANNA_APP_ID, home = PreviewShell with tabsWithRoutes().
- check_rules: bans builder code reachable from main_generated, registry.g and app/lib/shell/; fails on 3 deliberate bad imports, passes after restore.
- Build: web -t main_generated PASS; bundle --debug FAIL (no Android SDK, same on main.dart). APK proof deferred to FE-6.
- Tests: app 364, analyze clean. Details: docs/evidence/FE-5.txt

### Evidence T-BE-1  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE-2  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE-3  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence coupons merge (Architect Q3, before BE-4)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence BE-4 (DONE-CLAIMED, commit see git log "T-BE-4")
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence BE-5 (DONE-CLAIMED, commit "T-BE-5")
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE6 (status: DONE-CLAIMED, local; updated after the second Architect review)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE7 (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE9 (status: DONE-CLAIMED, scope per the Architect: no restaurant values on the generated path, wizard sends selected features; app page layout untouched)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE8 (status: DONE-CLAIMED, on the in-memory API; not run against a live backend)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-FE10 (status: DONE-CLAIMED, local run only; the CI job has not run on GitHub)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE4b  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE6  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE7  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE8  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Backend evidence, round 3 (inserted verbatim, heading level lowered) (branch mvp/sprint-1, HEAD at writing: fca266f). Local only, no push, no deploy.
Suite at HEAD: 393 tests, 0 failures, 0 errors.

### 1. Real `features` value in the build dispatch  [measured + src]
Test: apps/DispatchFeaturesFormatTest (commit 80b714c). It creates an app with features ["auth","store_catalog","store_cart","store_orders"], calls POST /api/v1/apps/{userId}/{appId}/build and captures the DispatchInputs sent to the GitHub client.
- features = `auth,store_catalog,store_cart,store_orders` (comma-joined, no spaces, same order the client sent)
- template = `store`, signing_url = null (so the input is not sent), api_base_url = value of app.api-base-url
- [src] AppsController.featuresOf, lines 167-181: skips blank entries, trims, returns null when the list is empty.
- [src] Dispatch input names: build_id, app_id, app_name, template, features, api_base_url (+ signing_url only when not null), ref "main" (GithubActionsHttpClient lines 43-51).
- Dependency check runs before the dispatch: store_orders without auth gives 400 FEATURE_DEPENDENCY_MISSING ("store_orders needs auth"). Any valid example must include auth and store_cart with store_orders.
- features = null (empty list): the client puts null in the dispatch inputs (JSON null). The workflow must tolerate it, or the wizard must not allow an empty list. build-apk.yml is not in the backend repo; not compared here.

### 2. T-BE8 tightening  (status: DONE-CLAIMED)
Commit: d9098c4 (base 908ea71)   Branch: mvp/sprint-1
- AT-4: asserts code = FEATURE_NOT_ENABLED as a JSON field.
- AT-1: home returns an explicit 200; customer A sees A's product in the category product list; customer B (with appId=A in query and X-App-Id header) never does.
- AT-6: reads orders[0].status = "ON_THE_WAY" and the order number from the customer's list instead of contains("way").
- AT-3: real legacy token with no typ claim (jjwt, app secret): 403 on /store/home, 200 on /profiles/{id}.
- AT-7: write check: POST /store-cart/{other}/items with another user's id = 403; the owner's own cart still 200.
- No assertion weakened or removed. Diff vs a92994e: TenantIsolationAcceptanceTest.diff.

### 3. Section 7: POSTs that return 200 (default status), same as main a92994e  [src]
No @ResponseStatus on these, identical on main: POST /apps/{userId}, /apps/{userId}/{appId}/build, /auth/login, /bookings/{userId}, /bookings/{userId}/{bookingId}/cancel, /coupons/{userId}/{code}/use, /store-coupons/{userId}/{code}/use, /loyalty/{userId}/redeem/{rewardId}, /store-cart/{userId}/items, /store-cart/{userId}/checkout, /store-cart/{userId}/coupon, /support/{userId}/messages, /addresses/{userId}/{addressId}/default, /webhooks/github.
New on this branch, 200 per Section 4: /app-auth/{appId}/login, /app-auth/{appId}/preview.
New on this branch, 201: /app-auth/{appId}/register, store-admin categories and products.
Unchanged 201 from main: /auth/register, addresses, payments methods, notifications, orders, ratings, booking-chat, booking-reviews.

### 4. T-BE6 details  (status: DONE-CLAIMED)
- ProductRequest (storeadmin/presentation/dto/ProductRequest.java): categoryId, name, brand, description, price (Double), oldPrice (Double), isNew (Boolean), sizes (List<String>), colors (List<String>), imageUrl.
- rating, ratingCount, soldCount are not request fields. If sent they are ignored and start at 0 (0.0, 0, 0) on create and update. Test: StoreAdminAcceptanceTest.ratingFieldsInTheRequestAreIgnoredAndStartAtZero.
- Goldens and their test: commit f97a9c3 (StoreAdminContractFixturesTest + 9 store-admin-*.json), not d3be083.
- BE-6 range: 83a44f6 (wip) and d3be083, diff from 2a0884a: 21 files, +949/-2, excluding the AGENT_TASKS sync commit 6356213. (The earlier 22 files +965/-17 counted that sync.) BE-7 (bbdd2e9): 9 files, +181/-2.
- docs/contracts/SHA256SUMS: 12 files, full sha256, `sha256sum -c` all OK (commit 80b714c). The 3 error-body goldens had unstable key order between runs; the fixture now writes message then code, so the shas equal the ones already sent to the frontend.

### Frontend note on the real features value (2026-11-28)
Backend value `auth,store_catalog,store_cart,store_orders` is a comma-joined string with no spaces, the shape build-apk.yml passes to `compose.dart --features` (parseFeatureList, tested). Open risk, not verified: when the features list is empty the backend puts JSON null in the dispatch inputs; whether GitHub accepts a null workflow_dispatch input (or rejects it with 422) is unverified, and build-apk.yml has default "" for features. Ask: the wizard must not allow an empty list for a composed store build, or the backend should omit the input / send "" instead of null.

### FE-6 real runs (frontend, 2026-11-28 03:50, branch mvp/sprint-1; status stays DONE-CLAIMED, only the Architect sets VERIFIED)
- PR #5 (OPEN, not merged): https://github.com/youssef235/flutter-feature-library/pull/5 . CI on the PR (run 46094058596, commit 1cd03b0): composition, rules, plan, test(app), test(features/admin), test(features/auth) all pass.
- fe6-proof-1 (store) FAILED: run 46093735248. Cause: the D14 grep guard in build-apk.yml found the text BANNA_AUTH_MODE in a doc comment of app/lib/host/generated_config.dart. Fix: comment reworded (92b68cb), no behaviour change.
- fe6-proof-2 (restaurant, legacy) SUCCESS: run 46093737304. package id app.banna.gen.aproof_rest_1, label Restaurant Proof, versionName 1.0.0-1cd03b0, size 36291572, library sha 1cd03b092a535dbc5d8ea34bdfe1eb0def68d636, app id proof-rest-1.
- fe6-proof-3 (store) SUCCESS after the fix: run 46094053523. package id app.banna.gen.a6b97141a9cb4, label Store Proof, versionName 1.0.0-92b68cb, size 33682140, library sha 92b68cb00adaa0f01bd2c4ab5b9c570d4ef22085 (= branch head at dispatch), app id proof-store-1.
- Dispatched on ref mvp/sprint-1 with library_ref empty. Runs 1 and 2 used a placeholder api_base_url; run 3 used the live backend URL. No APK was installed or run against a backend.
- compose.dart now exits 2 when FEATURES is empty (baf4450, CLI test). The compose step runs under bash -e, so a non-zero exit fails the job.
- Security: classic token revoked; a fine-grained token limited to the frontend repo (7 days) is in use and will be revoked after the last push. A ruleset protect-main exists but GitHub does not enforce it on a private repo of a free plan.

### Evidence R1 (2026-11-28, numbers only; Owner R1 OPEN of 15:17; status of tasks unchanged here)
- Backend: remote main 927bf7f = local HEAD (fast-forward from a92994e). mvn test 396 tests, 0 failures. One deploy (UPDATE 13:37:20-13:41:00 UTC), 1 of 5 slots used (4 left). Env PUT 16:02 was a rolling restart, no slot.
- Live smoke: health 200; Owner login 200; store app register 201; same customer on another app login 401; store/home 200; store-admin with an app token 403 WRONG_TOKEN_TYPE; /apps with an app token 403.
- Store-admin: POST category 201, GET products 200, DELETE 204. Store-coupons: own userId 200, another userId 403, preview tpl-store 200, restaurant app without the feature 403 FEATURE_NOT_ENABLED. Sequences 8 of 8 healthy.
- After the DB password change (16:04): health 200, login 200, register 201, login 200, store/home 200.
- Smoke accounts: app_users before 6, after 1 (the preview user). 5 deleted (4 on store app 32ab4fa5, 1 on restaurant d659763b), 0 dependent rows. Export kept before deletion.
- Tokens at 16:08: r1e revoked (401 confirmed), r1d revoked. banna-apk-pipeline (fine-grained, frontend repo only) was standing at that time; deleted by the Owner 2026-11-29 23:49. ECtoken expired.
- Frontend: main e42d6d6 (PR #5 merged, normal merge, branch mvp/sprint-1 kept at 81a85e0). CI on 81a85e0: run 46151133607 success. Frontend branch push done at 15:44 (2514860..81a85e0); no push is possible now (no token).
- APK: build-apk run 46151551174 success on main e42d6d6. Inputs: template store, app 32ab4fa5, features auth,store_catalog,store_cart,store_orders (compose added profile), api_base_url https://app-builder-backend-8b270.containers.snapdeploy.app. Release apk-r1-32ab4fa5: package app.banna.gen.a528c3abd150c, label "متجري", versionName 1.0.0-e42d6d6, 33354272 bytes, debug signing. Not installed or run on any device by an agent.
- Web: not deployed from main. README says the live web is https://app-builder-demo.pages.dev, built and published from a zip by the backend side, nothing deploys on push; netlify.toml is unused and its site returns 404. md5 of the published build vs its zip: compared later, equal (b9fee42ae7bf6e4886be0a179a3a402a, see the six-point summary, point 3).
- R1 UPDATE (2026-11-29 02:00, backend agent): [live] unless marked.
  - Running sha (updated 2026-11-29 02:41, backend agent): code = 02ba3ecd1c (last code commit on mvp/sprint-1, pushed 02:04:54 EET), running as 373ac9e625 (docs-only commit on top, 02:09:11). [src + relayed] The Owner's git pull in C:\binaa\app-builder-backend reached 373ac9e (relayed by the coordinator at about 02:10); the jar in C:\binaa\build was built from a robocopy mirror of that repo, LastWriteTime 02:12:43 (Owner-measured, relayed). The live banner object on store/home at 02:23 proves the jar contains the banner commits. Commits after the build (354074d, 7882fd6) change docs only. Not read from the jar itself; C:\binaa\build is not a git repo. Laptop-side check if demanded: git -C C:\binaa\app-builder-backend rev-parse HEAD (expect 373ac9e).
  - Host: the Owner's laptop, port 8081, Neon DB, behind a Cloudflare quick tunnel and the Worker binaa-api-proxy.ynader2017.workers.dev. SnapDeploy containers are stopped until 2026-12-23 and were not started. Cloudflare Pages is the only web host.
  - Smoke through the Worker (status codes only): health 200 at 01:50 and 02:00; preview store categories and products 200.
  - JWT_SECRET: YES for the live host, a new secret was generated for the laptop and stored in the vault (value never printed). Not confirmed for the old Codespace and SnapDeploy envs.
  - Web (updated 2026-11-29 02:39, backend agent) [live]: Cloudflare Pages app-builder-demo serves c24c893, deployed 2026-11-29 02:28. version.txt = c24c893; published main.dart.js md5 = 8f56e134a8275903e35699707b68face = the zip's main.dart.js md5; zip md5 = 4a525d1c92e663b32d646173c6c05545. Temp Pages token deleted, verified dead, shredded. (The older c723e9e line is superseded; see Evidence R2-UX.)
  - Hosting risks (Owner decision 2026-11-29: hosting stays LOCAL until Phase 2 is finished, a TEMPORARY decision, zero cost, not a fix): laptop sleep takes the site down; the tunnel address changes on any cloudflared restart and the Worker then needs a redeploy; a tunnel failure gives Worker 530 with no failover; any backend code change needs a rebuild and a laptop restart (short downtime on the live site). A stable host must be decided BEFORE P2-L and P2-M (first external customer). No work on a new host now.
  - R1 smoke additions (2026-11-29 02:46, backend agent) [live, through the Worker https://binaa-api-proxy.ynader2017.workers.dev, status codes only, read-only, no user registered]: (1) login of the existing Owner account -> 200. (2) login of the same account with a wrong password -> 401 INVALID_CREDENTIALS. (3) store-admin route with a preview (au_) token -> 403 WRONG_TOKEN_TYPE. (4) store/home with a preview token -> 200 (banner object present, first category productCount still the seed value 124). The preview token came from POST /app-auth/tpl-store/preview, which the web preview calls on every open (no new user row is created by it per the earlier check, not re-measured here). The Owner password was read from the vault into a 0600 file, used in one request, shredded.
  - Risk (added 2026-11-29 per Architect SYNC update 5): the scheduled task BinaaBackend does not start java, so a laptop reboot takes the site down until someone runs run.ps1 by hand.
- (Superseded 2026-11-29) This evidence and the PLATFORM_VISION dashboard decision were later pushed to main through PRs.

### Evidence T-BE-ABI  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-BE-STORENAME  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-LIVE1  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-LIVE2  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-E2E-8  (status: DONE-CLAIMED, live staging ecd784e, status codes only, 2026-11-28 19:38)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-LIVE3  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-R2-HON  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-R2-PREVIEW  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-R2-PREVIEW-2  (status: DONE-CLAIMED)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence R2-UX phone frame and back button  (status: DONE-CLAIMED, requested by the Owner)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence tpl-store seed  (status: DONE-CLAIMED, data only, app id tpl-store only)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence T-ORDERS-IMG productImageUrls on the store-orders list  (status: DONE-CLAIMED, Owner request, recorded)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence R2-UX banner on store/home  (status: DONE-CLAIMED, exception R2-UX, Owner request)
Archived to docs/evidence/ARCHIVE.md (verbatim, 2026-11-30).

### Evidence OS-16 always-embedded preview  (status: DONE-CLAIMED, BIG, Architect verifies; accepted as DONE-CLAIMED 2026-11-29)
Commits on main: 4af90df (PR #28, merge 5adfde8), b3d1480 (PR #29, merge ef2fb24). Deployed to production under the Owner's general permission; version.txt ef2fb24.
  - Local: app 427 tests, core 30, check_rules exit 0. `flutter analyze` shows the same 2 issues under tools/ (not compared with main before my change).
  - live-verified (production, 1280x720): platform dark and phone light with real store data; owner still signed in after the preview opened; the iframe holds no owner token.
  - live-verified: /#/preview-embed/tpl-store, tpl-restaurant and tpl-bookings render with the "template demo data" notice; /#/preview-embed/app-1234 shows "المعاينة دي مش متاحة".
  - verified locally on the production source, not live (Architect ruling 5:09: no test hook in production): the app built from the ef2fb24 source (app/ unchanged since) with only API_BASE_URL pointed at a loopback server that answers 401 to the preview session request; a parent page on the same origin holds a sentinel in the owner session key and embeds the iframe. Result: the iframe shows the Arabic failure ("تعذّر تحميل المعاينة", reason "رمز 401", in-panel retry button); the parent receives exactly one message {type: binaa-preview, event: failed} from its own origin; the owner session key is unchanged after the failure and after a retry; no Authorization header was sent by the iframe; the retry sends a new session request and, while the server still answers 401, shows the failure again. Not run: a full owner-signed-in platform page with the iframe (only the sentinel key proxy).
  - NOT verified live: narrow (<1100px) stacked layout and lazy load (Owner checks manually; otherwise unit-test covered only).
  - Known limit: the /preview/<id> deep link lands on /home when signed in (Architect: not required). Only template ids from previewTabs are registered as /preview/<id> routes, and the embed route rejects any non-tpl id (live-verified: app-1234 shows "المعاينة دي مش متاحة").
  - Known limit: restaurant and bookings embeds use template demo data, no API session until P2-H (D16). Nothing implies a real order.
  - Checklist for future embed PRs: docs/evidence/EMBED-CHECKLIST.md.
  - Incident (2026-11-29, about 10 minutes): PR #28 reached production with a bug found only by the live check. On web the browser URL is the first route name, so `/preview-embed/tpl-x` was an unknown route, the iframe rendered nothing, and every app-details page showed a spinner forever; the phone column also had no dark background. Found by me in the live check right after deploy, fixed in PR #29 (one fix commit, regression test that fails without it), redeployed. Cause: the tests passed a route directly and never the browser-URL-first-route case; the live check should have run before reporting, not after.
Out-of-scope edits: none.

### Evidence Docker lane v4 on the Owner's laptop  (status: local, not CI; recorded 2026-11-29 23:5x, relayed by the coordinator)
Run: Owner laptop, 2026-11-29 23:15 EET, backend HEAD 5d1037cc8a3f477772675992d19cead67ba48a37 (p2d-flyway), script pg-lane-local-v4. Numbers below are as relayed from the Owner's run, not re-run by the frontend lane.
  - H2 suite: 528 tests, 528 passed (93 classes).
  - PG 16.16 isolation lane: 33 of 33 (6 classes, ManagerIdentityTest included after the fixture fix).
  - CRLF check: 0 files with CRLF in the contract directories. Boot on PG: up. Migration checks: 12 of 12.
  - SQL proof (app_managers: same email in two apps accepted, same app rejected, cascade): PASS.
  - pg_dump/restore rehearsal between two throwaway containers: passed locally (row 42 restored in the second DB; both containers removed). This is NOT the live Neon rehearsal: no Neon access, no V1..V8 apply, no live change.
  - Label: local Docker lane, not CI. GitHub Actions is not used for this result.
  - Not recorded here (unknown to the frontend lane): per-class PG counts, run duration, the raw result file pgl-result-v4.txt.

### Evidence R1 six-point summary  (2026-11-29, numbers only; points 1,3,5,6 relayed from the backend lane, 2,4 from the frontend lane; supersedes nothing above)
1. Backend: main 927bf7f (fast-forward a92994e..927bf7f). mvn test 396 tests, 0 failures. One deploy, one slot (UPDATE 13:37:20 UTC, COMPLETED 13:41:00 UTC). Smoke: health 200, login 200, register 201, store/home 200, store-admin POST/GET/DELETE 201/200/204, app token on store-admin 403 WRONG_TOKEN_TYPE, store-coupons 200 (other userId 403, feature off 403 FEATURE_NOT_ENABLED).
2. Frontend: main e42d6d6 (PR #5 merged). CI run 46151133607 success (on 81a85e0).
3. Web (app-builder-demo): built from a zip at 42cf50b (same code as e42d6d6, docs-only diff). Built md5 = published md5 = b9fee42ae7bf6e4886be0a179a3a402a. Later publishes (c24c893, ea5782a) are separate and recorded elsewhere, not folded here.
4. APK: run 46151551174 success on e42d6d6. Package app.banna.gen.a528c3abd150c, label "متجري", versionName 1.0.0-e42d6d6, 33354272 bytes, debug signing. api_base_url (build input) https://app-builder-backend-8b270.containers.snapdeploy.app (stopped until 2026-12-23; live API is the Worker). Not installed on any device by an agent.
5. Smoke accounts: app_users before 6, after 1. Exactly 5 deleted (4 on 32ab4fa5, 1 on d659763b), by email r1-smoke-%@example.invalid and display_name "R1 smoke". 0 dependent rows. Export kept.
6. Tokens: banna-sprint-r1e revoked (401 confirmed), banna-sprint-r1d revoked, ECtoken expired, banna-apk-pipeline deleted by the Owner 23:49. No live tokens remain with the lanes.
Hosting risks and current running sha: see the R1 evidence block above.

### Evidence archive of Phase 1 evidence blocks  (status: DONE-CLAIMED, SMALL, docs only; Architect SYNC update 2 item C, repeated request; PR #38, merge 73dd707d)
Commit: archive branch, merged 73dd707da574bfd7d709270998e5d4971def1bca.
  - docs/evidence/ARCHIVE.md (327 lines): 33 Phase 1 evidence blocks moved verbatim, from T-FE1 through R2-UX banner on store/home (the Phase 1 task, LIVE, E2E-8 and R2 blocks).
  - Check: every archived block was found byte-for-byte in the pre-move AGENT_TASKS.md (33 of 33). Headings and status labels are kept unchanged.
  - AGENT_TASKS.md in Section 6: each moved block is now its heading plus one line "Archived to docs/evidence/ARCHIVE.md". 949 -> 724 lines.
  - Kept in place (not moved): the template, Evidence R1 (both blocks), OS-16, the v4 block, the R1 six-point summary.
  - No statuses changed. No other file touched. No AT-/E2E- file touched. Which blocks count as Phase 1 was the frontend lane's call (every block from T-FE1 to R2-UX banner except R1); say if you want a different cut.
Out-of-scope edits: none.

### Plan P2-D-ENFORCE  (status: PLAN ONLY, NOT OPENED, BIG; backend lane draft relayed by the coordinator 2026-11-30 00:05; paper only, no execution)
1. الهدف: تنفيذ الـ Resolver فعليًا في مسار الـ build request. الصياغة تفضل "contract-tested" لحد ما يتنفّذ ويتحقق.
2. انقل الـ validator من test tree (ResolverContract) لـ package domain بدون Spring.
3. Catalog: ملف sha-controlled بيتحدّث بـ PR صريح بس. الـ blueprint المخزّن بيسجّل الـ catalog sha اللي اتحلّ عليه.
4. نفس الـ vectors ونفس فحوص الـ sha (SHA256SUMS + drift guard). ولا لمس لـ vectors d5d94244. ده بيقفل بند "schema_version 1 frozen with the vectors".
5. الاستدعاء من blueprint PUT ومن build request.
6. Dispatch: الـ build dispatch بياخد الـ resolved feature list (شامل autoAdd) مش قائمة العميل.
7. Errors: يفضل top-level 400 FEATURE_DEPENDENCY_MISSING، وتتضاف القائمة المنظمة (code, feature, ref) جواه. FeatureDependencies القديمة تتشال بعد parity بس.
8. الـ builds والـ blueprints الصالحة سلوكها ما يتغيّرش (store: auth, store_catalog, store_cart, store_orders).
9. نسخة الـ test tree تفضل لحد ما parity تتثبت.
10. اختبارات: كل فئة خطأ من الـ vectors على PUT وعلى build = 400 بالـ code + القائمة؛ الصالح ينجح؛ الـ dispatch input = resolved list؛ AT-/E2E- بدون تعديل.
11. Evidence: أعداد H2 وPG، sha الـ vectors وsha الـ catalog، matrix الأخطاء، موسوم "local, not CI".
12. Rollback: مفيش flag، rollback = revert الكوميت.
13. BIG: لا كود قبل فتحه صراحة. مطلوب قبل أي عميل خارجي. الترتيب: P2-D-ENFORCE ثم P2-F.

### One-pager rate limit on app-auth and manager-auth login  (status: DRAFT, not a spec, NOT OPENED, BIG; backend lane, relayed by the coordinator 2026-11-30 00:05; paper only)
1. Routes [src]: POST /api/v1/app-auth/{appId}/login و/register، POST /api/v1/manager-auth/{appId}/login، وكمان /api/v1/auth/login و/register (المنصة). حاليًا مفيش rate limit على أي منها [src PHASE2_TASKS Evidence M2/M3].
2. Buckets: (route class + appId + email مطبّع) ضد credential stuffing، و(route class + appId + IP) ضد scan واسع.
3. حدود مقترحة (تتعدّل): login 5 فاشلة/15 دقيقة لكل (appId,email)، و20/15 دقيقة لكل IP. register 10/ساعة لكل IP.
4. تنفيذ: in-memory (Caffeine أو map بـ TTL) في filter قبل الـ controller، من غير خدمة خارجية (صفر تكلفة). instance واحد (اللابتوب) كفاية؛ لو اتعدّد، جدول DB بـ app_id NOT NULL (قرار مستقل).
5. الرد: 429 + Retry-After، ومن غير كشف وجود الإيميل (نفس INVALID_CREDENTIALS بعد الحد). النجاح بيصفّر counter الإيميل بس.
6. مشكلة الـ IP [unproven]: الـ backend وراء Worker ثم tunnel، فـ remote address مش العميل. لازم نتأكد إن الـ Worker بيمرر CF-Connecting-IP وإن الـ backend بيقراه من header موثوق بس لما الطلب جاي من الـ tunnel. لحد ما نتأكد، limit الإيميل هو الفعّال وlimit الـ IP مش موثوق.
7. اختبارات: 6 محاولات غلط = 429 في السادسة؛ محاولة صح قبل الحد بتصفّر؛ appين مختلفين من غير تداخل؛ manager login نفس السلوك؛ باقي الـ routes ما تتأثرش؛ ولا لمس لأي AT-.
8. Out of scope: CAPTCHA، قفل حساب دائم، password reset (Section 15 بند 9).
9. تصنيف: بيغيّر auth/tenancy path، فهو BIG ويحتاج Architect ruling. Backlog قرار 6. مش مفتوح.
10. Evidence لما يتنفّذ: أعداد H2/PG، matrix الـ 429، موسوم "local, not CI".
أسئلة مستنية المهندس (answered, Architect ruling relayed by the Owner 2026-11-30 00:06): (1) rate-limit numbers in item 3: ANSWERED, they are proposals; the final values are decided in P2-L with the Owner. (2) CF-Connecting-IP forwarding by the Worker: ANSWERED, unconfirmed, do not assume it; it is measured in P2-L.

### Evidence pg_dump rehearsal on PG 18 (Neon copy), local, Owner-run  (status: [relayed] from the Architect relay of 2026-11-30 00:34; run by the Owner on his laptop about 00:30; not re-run by any agent; not CI; no go given for the live DB)
  - Dump: pg_dump, read only from Neon, with the postgres:18 Docker tool. A second dump was needed because PowerShell corrupted the first. No write to Neon.
  - Restore into a temporary postgres:18: 55 tables, users=23, user_apps=10. Only error: role neon_superuser does not exist (Neon permission, no data impact).
  - Jar: built from a fresh clone of p2d-flyway at HEAD 932b633b9dc323637055f39b19944e5642db6934. Ran on the restored copy, port 8082, ddl-auto=validate: health up.
  - flyway_schema_history: baseline at 1, then V2..V8 all success=t. After the migrations: users=23, user_apps=10.
  - Live site (port 8081) stayed up the whole time. The test jar was stopped.
  - NOT yet verified: (1) row counts of the six tables V4 wipes, before and after V4. (2) the 12 FK cascade checks on the PG 18 copy.
  - Open: 932b633 vs 5e65466 (the commit named in the handoff) is being compared by the backend lane, read-only; result not recorded here yet.
  - Still forbidden: merging PR #1, deploy, restart, any Neon change. The Owner go on the live DB has NOT been given. The old sentence "pg_dump rehearsal passed locally between throwaway containers" (v4 block) refers to a different, earlier run.
Out-of-scope edits: none.

## 7. Questions for the Architect (agents write here)

- Base check: `git merge-base --is-ancestor 3ade301 ef28d99` is true (3ade301 is an ancestor; chain 3ade301 -> 098b720 -> ef28d99). Baseline on ef28d99 itself: app 341 tests (run before FE-1; core 27 and the 30 features were not changed since 3ade301, full suite not re-run on ef28d99).
- Connector shape vs checklist 4.5: not checkable yet (docs/feature-checklist.md not in the repo). Against the Architect's description: lookup by type, nullable, missing partner ignored: yes (both). `requires`: StoreConnector has it, CoreConnector has none. Wire function: mine is `mount()` on an object holding eventBus and features (no `navigatorKey` parameter; CoreConnector takes a `navigator` getter, StoreConnector takes none). Deviations: no `wire(eventBus, navigatorKey)` signature, CoreConnector without `requires`. Will align when the checklist lands.
- FE-5 note: `flutter analyze` on a composed subset flags the platform `main.dart` imports of absent packages (relevant to FE-10). Connectors import their feature packages directly, so compose also lists connector packages in the pubspec block. `docs/feature-checklist.md` is still missing from the repo.
- B6 (frontend vs Section 10): deviations: none in the generated path. Connectors live in app/lib/connectors/, declare `requires`, ignore a missing partner (tests: store_connector_test, core_connector_test). Generated path has no hardcoded customer names or ids (grep of connectors, host, main_generated, shell). module.yaml vs feature-dependencies.json is covered by dependencies_test. analyze is clean incl. info. Known remaining: legacy main.dart still hardcodes 'مطعم الشرق' (restaurant blocks), planned for FE-9. Connectors import feature packages directly (host-level wiring, rule 11 holds since features never import each other). The Architect's earlier "wire function with eventBus and navigatorKey" shape is replaced by the coordinator's Connector interface (id, requires, mount).

### D-BE0 backend map (executor: backend, branch mvp/sprint-1, base a92994e)
(a) Flutter repo -> backend route -> module (Flutter files: flutter-feature-library/features/<f>/lib/src/data/repositories/spring_boot_<f>_repository.dart; backend: src/main/java/com/youssef235/appbuilder/<module>/presentation)
- store_catalog -> GET store/home, store/categories/{id}/products, store/search, store/search/trends, store/products/{id} (+reviews, reviews/summary) -> store/StoreController
- store_cart -> store-cart/{userId}, /items, /items/{entryId} (PUT+PATCH), DELETE {userId}, POST /checkout -> storecart/StoreCartController
- store_orders -> store-orders/{userId}?tab=, /{number} -> storeorders/StoreOrdersController
- store_coupons -> store-coupons/{userId}, /{code}/use -> coupons/StoreCouponsController (local-only branch coupons/local has a new cart coupon flow)
- store_payment -> payments/{userId}/methods (GET/POST/DELETE), payments/installments -> payments/PaymentsController (SHARED with restaurant, not store-specific)
- store_favorites -> favorites/{userId}, DELETE /{userId}/{productId} -> favorites/FavoritesController (SHARED generic module, stores itemId/itemName/price/rating, no store link)
- store_support -> support/{userId}/messages (GET/POST) -> support/SupportController (generic)
- auth -> POST /api/v1/auth/login, /register -> auth/presentation/AuthController
- profile -> /api/v1/profiles/{id} GET/PUT -> profile/ProfileController; settings -> /api/v1/settings/{userId} GET/PUT -> settings/SettingsController; notifications -> /api/v1/notifications/{userId} GET/POST, /read-all -> notifications/NotificationsController
(b) No backend: `admin`. Flutter SpringBootAdminRepository calls /api/v1/admin/apps/{appId}/{collection} and /media (flutter file spring_boot_admin_repository.dart:27,126); grep "api/v1/admin" in backend src/main = 0 hits. Spec BE-6 uses /store-admin/{appId}/..., a different contract (docs/admin-api-contract.md exists, not checked against the spec). favorites and support DO have modules, but they are generic (per user), not per store.
(c) UserApp: apps/data/UserAppJpaEntity.java: id, userId, name, template (String), features (single String, comma separated ids, split in apps/presentation/dto/AppResponse.java:23), configJson (TEXT, builder state), createdAt/updatedAt. apps/domain/UserApp.java:8,16. Features list is the chosen component ids.
(d) AppsController @RequestMapping /api/v1/apps: GET/POST /{userId}; GET/PUT/DELETE /{userId}/{appId}; POST /{userId}/{appId}/build, /keystore/export; GET /{userId}/{appId}/builds, /builds/{buildId}, /download-link, /download. Others: /api/v1/build-signing/{token}, /api/v1/keystore-export/{token}, /api/v1/webhooks/github. No collision with /api/v1/app-auth/** or /api/v1/store-admin/** (no existing prefix like that; apps/presentation/AppsController.java:41-150). Existing owner routes put userId in the path, the spec uses appId.
(e) Platform user id = UUID.randomUUID().toString() (auth/domain/User.java:23). Token: auth/domain/TokenIssuer.java, auth/data/JjwtTokenIssuer.java, JjwtTokenVerifier.java; filter common/security/JwtAuthenticationFilter.java (44 lines); OwnershipGuard.requireOwner(callerId,userId) in common/security. SecurityConfig permitAll: /api/v1/auth/**, /api/v1/health, swagger (common/config/SecurityConfig.java:45-49).
Store tables (no app_id today): store_categories, store_products, store_reviews, store_cart_entries, store_orders, coupons, coupon_uses, favorite_items, support_messages, payment_methods. Demo seeders: store/data/DemoStoreSeeder.java, coupons/data/CouponCatalogSeeder.java (ApplicationRunner, no flag today). No Flyway (ddl-auto=update).

Q1 (backend, blocks BE-3/BE-4): store_favorites, store_payment and store_support use the shared modules favorites, payments, support (restaurant uses them too). Spec D7/BE-4 lists only store modules. Should they be gated/scoped by appId too, and should a store app with a platform token still work on them? Proposal: scope them by appId for app tokens, leave platform tokens as today.
Q2 (blocks FE-8 vs BE-6): the Flutter admin repository calls /api/v1/admin/apps/{appId}/{collection}, which has no backend. The spec says /store-admin/{appId}/... Confirm the spec wins and the Flutter admin must be re-pointed.
Q3 (backend): local commits 56a8b53 (coupon cart flow) and 7c2ce30 (docs) are on branch coupons/local, NOT in mvp/sprint-1. They touch storecart/coupons/storeorders, which BE-4 rewrites, so merging later will conflict. When should they come in (before BE-4 or after)?
Q4 (backend): origin/main in the local clone is stale (e3fe4cb); mvp/sprint-1 is based on a92994e (the live commit). Fetch failed for lack of credentials (no standing git token, by design). Confirm that is the right base.

### Diff: docs/admin-api-contract.md (draft v1, design only) vs section 4 (executor note, no implementation)
1. Base path: contract /api/v1/admin/apps/{appId}/{collection}; section 4 /api/v1/store-admin/{appId}/{categories|products|orders}.
2. Collections: contract has store-categories and products (plus restaurant/booking ones, out of scope); section 4 adds orders and PATCH orders/{id}/status, which the contract lacks.
3. Update verb: contract PUT/DELETE /{id} (DELETE returns 204); section 4 the same for categories and products.
4. List shape: contract {items,page,size,total} with ?page&size; section 4 does not say. Needs a decision (default: follow the contract shape).
5. Images: contract allows only URLs from its media endpoint (upload, 1 MB) and rejects external URLs (IMAGE_NOT_ALLOWED); section 4/D11 is URL entry only, no upload. Conflict, section 4 wins per D11.
6. Admin auth: contract allows a platform admin by APP_PLATFORM_ADMIN_USER_IDS; section 4 is owner only.
7. Error body: contract {message,code,fields}; section 4 {message,code}.
8. Fields: contract has published, position, subtitle, iconKey, oldPrice, sizes, colors; section 4 says DTOs mirror existing Store* fields (to be listed in BE-6).
9. Contract says every app sees the same content until appId scoping; section 4 makes it per app.

### Answers to Architect checks (read-only, verified in git)
1. 65b5f1f ("Build progress: additive progress object on build status") IS an ancestor of a92994e (git merge-base --is-ancestor) and is on local main. It is already LIVE: a92994e was deployed at 00:53-00:57 EET on 28 Nov (health 200, progress field verified live, DONE elapsed 523). Nothing unreleased and nothing missing in the base. What R1 would ship on top of the live a92994e: only mvp/sprint-1 work plus the merged coupons/local (56a8b53, the cart coupon flow, tests green).
2. foundation/app-scoping exists locally, one commit 0c5e996 "docs: appId scoping and content-in-DB foundation design", docs only: docs/appid-scoping-design.md (36 lines, +36, no code). Sections: problem measured on the live DB, decisions with a recommendation, a per-table-group migration plan with versioned scripts, admin control, out of scope, open questions for the owner. It branches from an older base (21664de), so a plain diff against main looks big; the real change is that one file. Not merged, not reused. D1-D7/BE-4 here do not need it; it is a design only.
Baseline: the checklist says 328 tests. At a92994e my run was 329 (338-9). Now 358 green on mvp/sprint-1 (after BE-1..3 and the coupons merge).
- FE-5 completion evidence (response to ON HOLD): commit 055e877 (20 files, +1015/-6; docs and evidence in the same commit). Changed: connectors (connector.dart new, core_connector.dart, store_connector.dart), generated/registry.g.dart, host/{registry_env,generated_config,generated_app}.dart, main_generated.dart, pubspec.yaml (2 marker lines only), tests (generated_app_test new, store_connector_test), docs (composition-supported.json, feature-factories.json, evidence/FE-5.txt, AGENT_TASKS.md, TESTS.md, PROGRESS.md), tools (compose.dart, check_generated_imports.py, check_rules.sh). Out-of-scope edits: none (core_connector.dart and store_connector_test.dart touched only for the Connector interface). Generated pubspec block for the store preset (12 packages, `compose --features <all store ids>`): feature_auth, feature_profile, feature_settings, feature_notifications, feature_theme_mode (core group); feature_store_catalog, feature_store_cart, feature_store_payment, feature_store_orders, feature_store_favorites, feature_store_coupons, feature_store_support (store). Nothing for restaurant, booking, wallet or other features. Shared packages (app_core, material_ui) sit outside the block. Note: the committed app/pubspec.yaml block still lists all features for the platform app; composition rewrites it only in the build workflow (FE-6).

### FE-6 answers (frontend, 2026-11-28)
1. Package id on the legacy path: it does NOT change. gen_app.sh uses the hash scheme only for templates in docs/composition-supported.json (store); other templates keep the original scheme. Output: store proof-store-1 -> app.banna.gen.a6b97141a9cb4; restaurant proof-rest-1 -> app.banna.gen.aproof_rest_1; restaurant and bookings with app id 32ab4fa5-fe43-47c8-bd6e-a11a64a35f65 -> app.banna.gen.a32ab4fa5_fe43_47c8_bd6e_, identical to the output of the original script (ef28d99) for the same input.
2. versionCode: the workflow passes --build-number=github.run_number and --build-name=1.0.0-<sha7> on both paths, so it increases with every run of this workflow. Before, pubspec's fixed 1.0.0+1 was used (versionCode 1 for every build). Not verified on a real APK.
3. Inputs build-apk.yml expects: build_id, app_id, app_name, template, features, primary_color, secondary_color, theme_mode, api_base_url (required: build_id, app_id, app_name, template, api_base_url) plus the new optional library_ref (.github/workflows/build-apk.yml lines 4-15). The names the backend apps module sends: NOT found in this machine's backend checkout (grep for github/dispatch/inputs in src returns nothing; the checkout is on main at e3fe4cb). Backend answer (relayed by the coordinator, GithubActionsHttpClient.java lines 43-48, signing_url 49-51): it dispatches build-apk.yml with ref "main" and inputs build_id, app_id, app_name, template, features, api_base_url, plus signing_url only when signing is on (OFF now). Comparison: all names the backend sends exist in the workflow EXCEPT signing_url (not declared in build-apk.yml, before or after FE-6): harmless while signing is OFF, a rejected dispatch (unexpected input) the day it is turned on. The workflow's primary_color, secondary_color, theme_mode and library_ref are never sent by the backend (defaults apply, so app colours from the wizard do not reach the build). IMPORTANT: the ref is "main", so E2E-3 builds use the build-apk.yml and library code on main: mvp/sprint-1 must be merged to main (by the Owner) before the platform-triggered builds use compose; a dispatch on the branch only proves the workflow.
4. Counts: `git rev-list --count ef28d99..mvp/sprint-1` = 25 commits, 41 files, +2743/-202 (ef28d99 is the branch base, on the local push-safe branch). Against this machine's local `main` (a4fd5f6, merge base 8607b59) it is 79 commits, 274 files, +13610/-2111, so local main is behind the base: the Owner should compare with origin/main on his side. Secrets grep over the added lines (patterns: ghp_, github_pat_, npg_, postgres URL with credentials, AKIA keys, private key blocks, JWT literals): 0 hits. A looser grep for the words password/jwt/secret only hits tests, docs and code identifiers.

### FE-8 repository decision (frontend, question for the Architect)
features/admin (generic AdminRepository over collections, path /admin/apps/..., image upload) does not fit the contract (/store-admin/{appId}/..., http(s) image URLs only, D17). Proposal, in progress: a new StoreAdminRepository (domain) with Fake and SpringBoot (store-admin routes, paging base 0, size 20, response {items,page,size,total}) inside features/admin, general admin untouched, module.yaml and config kept. Alternative: a separate package feature_store_admin. Proceeding with the first unless the Architect objects. BE-6 DTOs (from the backend report): category {id,name,subtitle,productCount,position,iconKey,imageUrl}; product {id,categoryId,name,brand,description,price,oldPrice,rating,ratingCount,soldCount,isNew,sizes,colors,imageUrl}; order {orderId,number,userId,status,placedOn,etaLabel,itemCount,total,couponCode}; status PREPARING|ON_THE_WAY|DELIVERED|CANCELED with transitions; no stock field.

### Spec contradictions (frontend)
- FE-6 task text says "sha suffix on the package id"; the later review says stable per app. Applied the review (tools/gen_app.sh).
- FE-9 "Depends: FE-8" in section 5; started before FE-8 on the coordinator's instruction, limited to removing restaurant values and the wizard features.
- FE-8 spec "use features/admin if it fits": it does not (see above).

### Input names vs the backend dispatch (frontend, 2026-11-28)
The backend sends build_id, app_id, app_name, template, features, api_base_url (and signing_url only when signing is on) with ref "main". It does NOT send primary_color, secondary_color or theme_mode (nor library_ref), so the workflow defaults apply and the generated APK comes out with the default colours and light theme, not the wizard's colours. signing_url is not declared in build-apk.yml (harmless while signing is OFF). See FE-6 answers above.

### Input names comparison and features format (frontend, 2026-11-28, for Section 7)
1. Backend dispatch inputs (build_id, app_id, app_name, template, features, api_base_url; signing_url only when signing is on) against `.github/workflows/build-apk.yml` inputs: build_id, app_id, app_name, template, features, api_base_url all match by name. The workflow also declares primary_color, secondary_color, theme_mode (defaults "", "", light) and library_ref (default empty); the backend sends none of them. signing_url is not declared (harmless while signing is OFF; a dispatch with an undeclared input is rejected by GitHub with 422, so declare it before turning signing on).
2. primary_color, secondary_color and theme_mode are NOT sent, so the APK comes out with the default colours and the light theme, not the wizard's choice. Accepted for the MVP; fixing it needs the backend to send them.
3. Format of `features`: a plain comma-separated string of component ids, not JSON. The workflow passes it unchanged through the env var FEATURES to `dart run tools/compose.dart --features "$FEATURES"` (compose splits on commas and trims; empty entries are ignored; auth and profile are always added, requires are auto-added) and to `--dart-define=BANNA_FEATURES`. Example of a value the workflow accepts: `store_catalog,store_cart,store_orders`.
4. Not verified by me: a REAL value from the backend dispatch. The backend repo on my box has no dispatch code, so the example above is the workflow's accepted format, not captured backend output. Request: the backend agent should paste one real `features` value from its dispatch test.
5. Proof the ids reach compose.dart unchanged: build-apk.yml (step 'Compose features (composed templates only)') sets `FEATURES: ${{ inputs.features }}` and runs `dart run tools/compose.dart --features "$FEATURES"`; the workflow itself does no splitting, compose.dart line 205 does `split(',').map(trim)`. Run with FEATURES=store_catalog,store_cart,store_orders and `--print` gave `auth,profile,store_catalog,store_cart,store_orders`. Real backend value: still requested from the backend agent.
6. compose.dart hardening (Architect round, tests in app/test/generated_app_test.dart): input split and trim in `parseFeatureList` (tools/compose.dart line 35, used at line 213: spaces around each id trimmed, empty entries dropped); unknown id or typo -> `ComposeException('unknown feature "<id>"')` (line 58) -> main prints it to stderr and `exit(2)` (line 235) BEFORE any file is written, so the workflow step fails and no app is built without the feature. New tests: parseFeatureList trims/drops empties; typo store_catlog, Store_Catalog and 'store catalog' all fail with the exact message; CLI test: `--features ' store_catalog , store_cart '` prints the resolved ids, and an unknown id exits 2 with the message and leaves the pubspec unchanged and the registry unwritten. app 380 tests.

### PLATFORM_VISION recorded (frontend, 2026-11-28)
`docs/PLATFORM_VISION.md` copied unchanged, 199 lines, sha256 d81278ffe020337f8a97298de2697601ca75a55cb62eb87ee1aa9ac1e460c381 (matches the value relayed by the coordinator). Commit `docs: add PLATFORM_VISION (reference only)`. Reference only; no Phase 2 work.
Update 2026-11-28 15:20: current `docs/PLATFORM_VISION.md` is 205 lines, sha256 18cfa99e3f642aafa26c0fe070649db105a6ef1b4499b9debd94becea73aa5a0 (it now also records two Owner decisions: the two build paths, and iOS and desktop as official targets). Still reference only; no Phase 2 work until PHASE 1 CLOSED.

Update 2026-11-28 16:25 (Owner decision, per-app dashboard, documentation only): current `docs/PLATFORM_VISION.md` is 236 lines, sha256 21c38413ce99097bbcdce2db6f7d434a94f0597743c63637afe22a220a55c78f. Same file to be copied byte-identical to the backend repo. Local commit only; push deferred until a new Owner-approved token.

### R2-1 abi input for build-apk.yml (frontend, 2026-11-28 17:15)
Cause of R2 (white screen then close on a PC emulator): commit 8415427 pinned `--target-platform android-arm,android-arm64`, so the APK had no x86_64 libraries. `build-apk.yml` now has one input `abi` (choice, default `arm`): `arm` = android-arm,android-arm64 (phones, as before, about 33 MB); `emulator` = adds android-x64, versionName suffix `-emu`; `universal` = every ABI Flutter can build, suffix `-uni`. Deviation, with reason: Flutter 3.50.1 (`flutter build apk -h`) only accepts android-arm, android-arm64 and android-x64, so `android-x86` cannot be requested and `universal` builds the same ABIs as `emulator`, only the suffix differs. The package id does not change. The release notes now print the abi input and the native ABIs found in the APK. The backend sends no `abi`, so it builds `arm`; adding `abi` to the wizard needs a backend dispatch change and a deploy, so it is deferred to P2-K (targets). Until then use a manual dispatch from GitHub Actions with abi=emulator. Pushed in PR #6 (merge 14e7d12); run 46159467064 with abi=emulator built an APK with armeabi-v7a, arm64-v8a and x86_64 libraries (51614100 bytes, versionName 1.0.0-14e7d12-emu), and the Owner confirmed the login screen opens on his emulator.

### P2-K (part) APK type picker in the build step (frontend, 2026-11-28 18:05)
Owner request (voice note 18:00): choose the APK type in the site before building. The app page now shows "نوع ملف الـ APK" with three options (موبايل ARM, default; محاكي x86_64; نسخة مجمّعة universal) above the build button, and after a successful build a "بناء نسخة تانية" link brings it back. `POST /apps/{userId}/{appId}/build` now sends a JSON body `{"abi":"arm"|"emulator"|"universal"}` (before: no body). BACKEND NEEDS: accept the optional `abi` (missing or empty means `arm`; reject any other value with 400), and pass it as the `abi` input of the build-apk.yml dispatch. Until the backend forwards it, every site build stays ARM. `emulator` and `universal` build the same ABIs today (arm, arm64, x86_64) because Flutter 3.50.1 cannot build x86; the labels say what the file contains. Not verified: a real universal build; the backend forwarding; the live site.

### LIVE-1 and LIVE-2 generated store app (frontend, 2026-11-28 18:56)
LIVE-1: the generated app never loaded the store catalog, so the home tab spun forever. `generated_app.dart` now calls `ensureCatalogLoaded()` after sign-in (commit c524cf8, test `app/test/generated_home_loads_catalog_test.dart` failed before, passes after). Merged to main with PR #7 (merge 7bde533).
LIVE-2: the generated app composed settings, notifications, coupons, favorites, support, payment and theme_mode routes but nothing opened them; only the four tabs (home, cart, orders, profile) had an entry point. A fifth tab "المزيد" (`app/lib/shell/more_screen.dart`) lists every composed screen without a tab, filtered by the routes the build has; no extra screens, no tab when there is nothing to list. Test `app/test/generated_more_tab_test.dart`. The preview in `main.dart` does not add the tab (deferred). Restaurant and bookings templates are not composed in generated apps (D8), so they are out of scope.

### LIVE-3 generated app light and dark (frontend, 2026-11-28 19:03)
`themeMode: light ? dark : mode` in `generated_app.dart` is intentional: the Midnight tokens (`MidnightThemeConfig.light`) draw light and dark, not Flutter's ThemeMode. The real bugs were two. (1) The generated host never called `ThemeModeFeature.announce()`, so a saved theme_mode choice was lost on restart (the old `main.dart` path did call it). (2) The Settings theme picker only set Flutter's ThemeMode, so it changed nothing visible. Now the host announces the saved choice at start, and when theme_mode is not composed the Settings picker sets the tokens (system follows the platform brightness). When theme_mode is composed it owns the choice and Settings does not override it. Test `app/test/generated_theme_test.dart` (two of three cases failed before the fix). Not run on a device.

### BE-ABI and BE-STORENAME (backend, 2026-11-28 19:15)
BE-ABI (commit 8325615): `POST /apps/{userId}/{appId}/build` accepts an optional JSON body `{"abi":"arm"|"emulator"|"universal"}`. Missing or empty means `arm`; any other value returns 400. It is forwarded as the `abi` input of the `build-apk.yml` dispatch. Verified live on the staging Codespace: a dispatch with `abi=emulator` ran with ABI=emulator in the job log, and the latest Owner build ran with ABI=universal.
BE-STORENAME (commit ecd784e): `GET /api/v1/store/home` used a hard-coded demo store name. It now returns the app's own name from the apps table (port `StoreNamePort`, adapter over `AppsRepository.nameOf`). A blank or unknown name falls back to a generic Arabic word for "the store". Live check: the Owner's app returns its own name; `tpl-store` returns its row name. Full backend suite: 400 tests, 0 failures. Two assertions changed by design (the old demo name in `StoreServiceTest` and `StoreControllerTest`); one new test covers the fallback. No AT- or E2E- test was edited, skipped or weakened.
Live diagnosis of the Owner's Home tab (frontend cause, see LIVE-1): `GET /store/home` answered 200 in about 1.3 s through the tunnel; the backend was not the cause.
Cleanup: one diagnostic app user in the Owner's app was deleted from `app_users` (rowCount 1, verified 0 after), with the Owner's approval relayed by the coordinator.
Deploy state: staging Codespace runs `mvp/sprint-1` at ecd784e. `origin/main` of the backend is still 927bf7f. The SnapDeploy containers are stopped (free hours exhausted until 2026-12-23). Not verified: Postgres pooler limits under real load; the Owner's APK against the new name (needs a rebuild only for the frontend fix, not for this one).

### E2E-10 diagnosis (backend, read-only, 2026-11-28 19:36) [measured]
Run from inside the staging Codespace through its public URL, no restart, no deploy, no write. POST /api/v1/app-auth/tpl-store/preview -> 200 (token plus au_ user id, email preview@template.invalid). POST /api/v1/app-auth/6de21f7b-c08a-4010-9e4b-4cc57083182f/preview -> 403 {"code":"PREVIEW_NOT_ALLOWED","message":"Preview is only available for template apps."}. CORS preflight from https://app-builder-demo.pages.dev on the preview route -> 200.
Reading: the backend answers as designed (D10: preview is for template apps only). The failure on the Owner's own store app is the web asking `preview` for a real app id. Fix belongs to the frontend lane: the wizard/app-page preview must use `tpl-store` for the store template, never the real app id. Separate fact: the Codespace was found STOPPED at about 19:24 (public URLs 404 from about 19:22 to 19:28) and was restarted; that outage may also have affected tries made in that window.
Staging note: after any Codespace stop the Java app must be started again and port 8080 reset to Public. The Owner's APK depends on this URL.

### Web publish state (frontend numbers, relayed by the coordinator, 2026-11-28 19:25)
- Published now on app-builder-demo.pages.dev = commit 02d5a1f. Evidence: version.txt returns 02d5a1f, and the md5 of the published main.dart.js = 9652c5123b0028c7a092db4e898014b2, equal to the one in the deploy zip (app-builder-web-apps-02d5a1f.zip).
- A new build from main (same tree as ad13593, because PR #10 is docs only): main.dart.js md5 = 2acc665e950cff17c25ab732a104bcb6, version.txt = 474af80. The md5 differs from the published one as expected (the sha is baked into the build).
- Web code difference between 02d5a1f and main: 3 files under app/lib (generated_app.dart, more_screen.dart new, preview_shell.dart). No visible change in the web itself: the "More" tab does not show in the preview, the rest affects the generated APK. A new web publish is not needed for the fixes, but the published web does not equal main literally.
- Publish steps are in 3 lines in docs/R1-runbook.md (section "Web publish").

### Live backend state and a question for the Owner (backend, 2026-11-28 19:20)
Numbers [measured at 19:18 unless noted]: the `api_base_url` baked into the Owner's latest APK (build 951102d2, run 46165166684, 16:26Z) is the staging Codespace URL on port 8080 (`https://<codespace-name>-8080.app.github.dev`; it is the Codespaces forwarded URL, no secret in it). `GET /api/v1/health` returns 200 in about 1.2 s. The Codespace runs `mvp/sprint-1` at ecd784e.
Keep-alive: the Codespace stays awake only while a cloud browser session keeps its page open (no other keep-alive exists; GitHub's own idle timeout, the free monthly core-hours and the lease length are not measured). The URL stays the same while this Codespace exists, but it dies if the Codespace is deleted or the quota runs out. The SnapDeploy containers are stopped (free hours exhausted until 2026-12-23) and were not started.
DECIDED by the Owner, 19:30 (voice note, relayed): he has not shipped an app to a real customer yet, so we wait. Work on the current version until SnapDeploy hours return (2026-12-23) or the backend moves to an always-awake server. Nothing paid, nothing changed.

### Classic token question for the Owner (backend, 2026-11-28 19:28)
Technical check in the live Codespace env at 19:28 EET on 2026-11-28 (not from the Owner): the backend's dispatch token is type `ghp` = classic (not fine-grained). No value was read or printed.
QUESTION FOR THE OWNER: keep the existing banna-apk-pipeline token, or move to a classic-free setup? Agreed procedure if he chooses the new one: create a fine-grained token (frontend repo only, Actions + Contents read, with an expiry), put it in the backend env, run one test build from the site, then delete the classic token. No token value is printed anywhere.

### Owner actions pending (recorded at the Owner's request via the coordinator, 2026-11-28)
Status (2026-11-28 03:50): steps 1 to 3 DONE by the frontend agent with the Owner's delegation (fine-grained PAT limited to the frontend repo, the classic token revoked); step 4 (pg_dump) is not mine and is not done. See the FE-6 evidence below.
Order when the Owner is back:
1. [x] Push the frontend branch `mvp/sprint-1` only (frontend repo; no push to main, no backend push).
2. [x] Open a PR from `mvp/sprint-1` WITHOUT merging it.
3. [x] Dispatch `build-apk.yml` twice as in `docs/evidence/FE-6-dispatch.md` (store with the dummy app_id, and the restaurant check).
4. [ ] Then pg_dump from the live DB and restore it locally (BE-9 item).
When the dispatches run, the Owner hands over the run URL and the proof block (aapt output) for the evidence in Section 6.

### Backend files stored (frontend, 2026-11-28)
`docs/contracts/SHA256SUMS` (12 files, `sha256sum -c` -> 12 OK, replaces the 9-file list), `docs/evidence/R1-runbook.md` (backend runbook v4), `docs/evidence/BE-8-TenantIsolationAcceptanceTest.diff` (backend commit d9098c4) and `docs/evidence/BE-round3-features-be8-be6.md`, copied unchanged as relayed.

- D13 fact for the settings question (backend agent, 2026-11-29 02:39) [src, not re-tested live]: `/api/v1/settings/{id}`, `/api/v1/notifications/{id}` and `/api/v1/profiles/{id}` are in the BOTH list of RouteClassPolicy (D13), so an au_ app token may call them, and OwnershipGuard requires the path id to equal the token subject. An au_ token with its OWN au_ id works; an au_ token with the owner's platform id gets 403 by design. So the preview settings 403 is fixed on the frontend by sending PreviewSession.userId; no backend change. No backend edit was made for it.

## 8. Review log (Architect writes here)

| Date | Task | Result | Reason / required change |
|---|---|---|---|
| 2026-11-28 | — | file created | Sprint starts with D-BE0 and D-FE0. |
| 2026-11-28 | D-BE0 | VERIFIED | Excellent report. (Relayed by the parent agent, 01:47.) |
| 2026-11-28 | D-BE0 Q1 | D13 (binding) | favorites, payments, support are shared with restaurant. Do NOT add app_id columns to them (see D13 in section 3). |
| 2026-11-28 | D-BE0 Q2 | answered | The spec wins. /store-admin/{appId}/... is the contract. Do not implement /api/v1/admin/**. Also read docs/admin-api-contract.md (see the diff in section 7). |
| 2026-11-28 | D-BE0 Q3 | answered | Owner CONFIRMED: after BE-3 is DONE-CLAIMED and before BE-4, merge coupons/local into mvp/sprint-1 (one merge commit). |
| 2026-11-28 | D-BE0 Q4 | answered | Base a92994e is correct (it is the live commit). Do not fetch or push. The Owner will reconcile origin/main before R1. Order: BE-1, then BE-2 and BE-3, then the coupons merge, then BE-4, BE-5, BE-6, BE-7, BE-8. |
| 2026-11-28 | D-FE0 | VERIFIED | Notes accepted: connectors must cover the favorite-toggle block (main.dart 531-568), 569-579 and 638-646 plus the loadFor group logic (767-773, payment total 0 moved as-is). UserSignedIn/Out, session-expired and profile forwarding belong to the core connector (FE-1). Restaurant blocks (582-619, hardcoded name) stay in legacy main.dart until FE-9. feature-checklist.md missing: Owner is locating it; meanwhile use docs/pitfalls.md, feature-depth.md, vision.md and tools/check_rules.sh; if still missing at FE-5, write it as a question in section 7. features/admin is not wired and its path has no backend: section 4 wins; FE-8 repository must call /store-admin, reuse UI parts only if they fit, state the choice in evidence, platform app only. Order: FE-1, FE-2, FE-4, FE-3, FE-5, FE-6, FE-7, FE-8, FE-9, FE-10. |
| 2026-11-28 | FE-2 | REJECTED | Missing evidence and one weak test. Fix in one small commit "T-FE2: fix review": (1) show the unit test proving the store connector does nothing and does not throw when store_cart is absent; (2) FE-1 follow-up: unit test pinning the sign-out order, or restore the original order with a one-line justification; (3) strengthen the add-to-cart test (cart actually contains the product with the expected quantity). Update the FE-2 evidence with the new sha and counts. FE-4 not to be DONE-CLAIMED before this. |
| 2026-11-28 | FE-4 | ON HOLD | Until "T-FE2: fix review" lands. Add: (1) evidence that existing platform auth tests are unchanged (git diff --stat of old test files, expected empty); (2) forApp(appId) rejects an empty appId with a unit test. New decision D14 (section 3): BANNA_AUTH_MODE stays optional, default platform, legacy path and platform app only; the generated store app must not depend on it (FE-5 hardcodes app mode and fails fast without BANNA_APP_ID; FE-6 passes BANNA_AUTH_MODE=app and checks a store build never resolves to platform). |
| 2026-11-28 | FE-2 | VERIFIED | FE-1 follow-up closed (sign-out order restored, pinned by test). |
| 2026-11-28 | FE-4 | VERIFIED | D14 enforcement still open: FE-5 (hardcode app mode, fail fast on empty BANNA_APP_ID) and FE-6 (explicit BANNA_AUTH_MODE=app plus a check that a store build never resolves to platform). Next: FE-3, then FE-5. FE-7 may start against the BE-2 contract (section 4); BE-2 is DONE-CLAIMED, not verified, so do not depend on its internals. |
| 2026-11-28 | FE-3 | VERIFIED | Carry-over to FE-5: the generated home is the store shell (shell/preview_shell.dart with tabsWithRoutes()), not ComponentsScreen. |
| 2026-11-28 | FE-5 | APPROVED option (a) | Run both `flutter build bundle --debug -t lib/main_generated.dart` and `flutter build web -t lib/main_generated.dart` with the workflow's dart-defines; report which passes. APK acceptance moves to FE-6 (write under Deviations). Pushing is the Owner's job; do not try to push. |
| 2026-11-28 | BE-1, BE-2, BE-3 | VERIFIED (evidence accepted) | Relayed by the coordinator; the Architect's original text is not in the backend file. |
| 2026-11-28 | coupons merge | ACCEPTED | Relayed by the coordinator. |
| 2026-11-28 | BE-4 | DONE-CLAIMED | Commits 9b7c8f6 and b8b0b3a (backend). Awaiting Architect review. |
| 2026-11-28 | BE-5 | DONE-CLAIMED, review pending | Commit 7eda5a9 (backend). Awaiting Architect review. |
| 2026-11-28 | FE-5 | ON HOLD | Evidence incomplete: add commit sha, changed files, out-of-scope edits, and proof of the acceptance line "generated pubspec contains only store, core and shared packages" (list the packages of the generated block for the store preset, max 15 lines). Web build accepted as local proof (no Android SDK); APK proof stays in FE-6. (BE-4 REJECTED, BE-5 ON HOLD, Q1 approved: texts pending from the Architect.) |
| 2026-11-28 | BE-4 | REJECTED | Fix in one commit: (1) D16 contradiction: replace "BOTH = everything else non-platform" with an explicit BOTH list (favorites, payments, support, profiles, settings, notifications); everything else is unclassified and returns 403 WRONG_TOKEN_TYPE for app tokens; final route table + named restaurant/booking 403 tests in the evidence. (2) Add the deleted-app token test (403/404 with a code, never 500). (3) Rewrite the evidence in section 6 format; reconcile 364 vs 369. Plus questions a/b/c in section 7. (Summary of the Architect message relayed by the coordinator.) |
| 2026-11-28 | BE-5 | ON HOLD | Until BE-4 closes. Add to its evidence: commit sha, test names, confirmation that profiles/settings/notifications are in the explicit BOTH list, one line that the app_users email is not logged. |
| 2026-11-28 | Q1 allow-template-register | APPROVED for tests only | Conditions: default false in the main config, a test proving the default rejects with 403 REGISTER_NOT_ALLOWED, never set in any deploy env var. |
| 2026-11-28 | FE-5 | VERIFIED | The APK acceptance line stays on FE-6; if the real build fails because of FE-5 code, FE-5 is reopened. Make sure compose.dart is idempotent and that running it locally can be undone cleanly (git restore of app/pubspec.yaml); the committed pubspec must not be left rewritten. |
| 2026-11-28 | BE-4 | VERIFIED | 3 commits 9b7c8f6, b8b0b3a, 2e6cc4f; 372 green. BE-4b (small, P0, before finishing BE-6): give coupons and coupon_uses new table names (e.g. store_coupons_v2 / store_coupon_uses_v2), update OldSchemaBootTest to boot on the OLD coupons tables with rows, and prove old rows stay; the Owner drop list becomes empty (old tables optionally listed as orphans). Report in section 6 format (max 10 lines). Postgres was not tested (H2 only): say so in the R1 runbook. |
| 2026-11-28 | BE-5 | VERIFIED | Commit 7eda5a9. |
| 2026-11-28 | Next | order | BE-6 continues on D17 but no DONE-CLAIMED before BE-4b. Then BE-7, BE-8. FE order: FE-6, FE-7, FE-8 (after BE-6 evidence gives the paging base), FE-9, FE-10. After BE-8: docs/R1-runbook.md (max 60 lines, no execution). |
| 2026-11-28 | FE-7 | VERIFIED (code and tests) | The live acceptance line (local backend, demo products, screenshot) is deferred to the BE-8 local run, after BE-7 seeds exist; any failure reopens FE-7. Add in one small step: (1) a contract test using the EXACT JSON the backend returns for POST /app-auth/{appId}/preview and /login (copied from the BE-2 test output; token typ=app, au_ user id, appId); the frontend parser must read it; put the fixture path in the evidence. (2) Evidence block for T-FE7 in section 6 format. |
| 2026-11-28 | FE-6 | OPEN (second review) | Stable package id (short hash of appId only; library sha only in release notes and versionName), answer a/b/c, workflow prints the aapt proof block to release notes and $GITHUB_STEP_SUMMARY, finish docs/evidence/FE-6-dispatch.md, T-FE6 evidence block, dummy app_id, no push by the agent. The Owner pushes only after Architect approval. |
| 2026-11-28 | FE-9 | START APPROVED | Scope limited to removing hard-coded restaurant values from the generated path and making the wizard send the selected features. Do not touch the app page layout (FE-8 adds "Manage store"). |
| 2026-11-28 | FE-8 | START NOW | On the in-memory API with ONE constant for the paging base; adjust when BE-6 reports the base. |
| 2026-11-28 | OWNER DECISION | recorded | The platform has not launched to customers, so all store and coupon data on the live DB is demo. Restaurant coupons and their usage rows are NOT migrated; the old coupon tables stay as unused orphans; the seeder fills the v2 tables. The Owner drop list is empty and needs no approval at R1. Platform tables (users, user apps) are never touched. For BE-4b question 1 (old unique constraints): if any of the 6 tables kept under their old names has an old unique constraint without app_id that would block two apps from holding the same value, do not add manual steps: give that table a new name as done for coupons, and extend OldSchemaBootTest to prove it. Report which tables (if any) changed. (Relayed by the coordinator as the Owner's direct decision.) |
| 2026-11-28 | FE-6 | READY for Owner dispatch (not VERIFIED) | Push of mvp/sprint-1 approved (frontend repo only). VERIFIED only after the real build succeeds and the proof block matches. Before dispatch answer in section 7: (1) does the package id scheme apply to the legacy path (must not change); (2) does versionCode increase per build; (3) input names vs what the backend dispatches (file and lines); (4) git log/diff counts for main..mvp/sprint-1 and the secrets grep summary. |
| 2026-11-28 | FE-7 | contract golden files | The fixtures must be golden files produced by the backend (docs/contracts/app-auth-register.json, app-auth-login.json, app-auth-preview.json, token replaced by a fixed placeholder in the written file only), copied into the frontend repo with a parser test; sha256 must match in both repos. |
| 2026-11-28 | FE-9 | ON HOLD | Until the evidence block has commit 2bb32a7, the grep command and output, and the 374 count (added, see section 6). |
| 2026-11-28 | PLATFORM_VISION | RECORDED | Phase 2 file added as reference only. Gate: Architect writes PHASE 1 CLOSED. No Phase 2 work before it. |
| 2026-11-28 | BE-4b | VERIFIED | Backlog note: the column DEFAULT 'tpl-store' hides an insert without app_id; Flyway (P1) fixes it. |
| 2026-11-28 | BE-7 | VERIFIED (code) | Matches D18. Section 5 text for BE-7 updated to D18. |
| 2026-11-28 | FE-7 | VERIFIED | |
| 2026-11-28 | BE-8 | REJECTED | One hardening commit required; the backend is working on it. |
| 2026-11-28 | BE-6 | stays DONE-CLAIMED | Open items at the backend. |
| 2026-11-28 | FE-6 | VERIFIED | Recorded by the frontend agent as relayed by the Owner in his message of 15:17 (the Architect's original text is not in this file). Evidence: Section 6 and the FE-6 real runs block. |
| 2026-11-28 | FE-8 | VERIFIED | Same relay, 15:17. |
| 2026-11-28 | FE-9 | VERIFIED | Same relay, 15:17. |
| 2026-11-28 | FE-10 | VERIFIED | Same relay, 15:17. |
| 2026-11-28 | BE-6 | VERIFIED | Same relay, 15:17. |
| 2026-11-28 | BE-8 | VERIFIED | Same relay, 15:17. |
| 2026-11-28 | BE-9 | VERIFIED | Same relay, 15:17. |
| 2026-11-28 | R1 | R1 OPEN | Same relay, 15:17. Order given: backend origin cleanup, JWT_SECRET confirmed by the Owner, R1 runbook, new fine-grained PAT from the Owner, backend push and merge and one deploy, frontend PR #5 merge, live smoke, APK dispatch. No tests or new tasks. |
| 2026-11-28 | BE-ABI | VERIFIED | Condition (form only): evidence in Section 6 format (added), and name the 400-on-wrong-abi test (anyOtherValueIs400AndNeverDispatches). Relayed by the Owner, 19:17. |
| 2026-11-28 | BE-STORENAME | VERIFIED | Same relay and same form condition. |
| 2026-11-28 | LIVE-1, LIVE-2, LIVE-3 | VERIFIED | The Owner confirmed on a real device at 19:23 (relayed). |
| 2026-11-28 | E2E-1 to E2E-7, E2E-9 | PASS (Owner report) | Reported by the Owner at 19:23, on his device. |
| 2026-11-28 | E2E-8 | PASS (live, status codes plus content check 19:51) | See Evidence T-E2E-8 in Section 6. Architect accepted at 19:50. |
| 2026-11-28 | R2-HON | VERIFIED | PR #11, merge 5590924, CI green (run 46170715392). Architect, 19:50 (relayed). |
| 2026-11-28 | E2E-10 | FAILED (Owner report, 19:30) | On his store app 6de21f7b the button "معاينة التطبيق" shows "تعذر فتح المعاينة حاول مرة أخرى". Diagnosis in Section 7 ("E2E-10 diagnosis"). |
| 2026-11-28 | R2-PREVIEW | OPENED (R2) | Architect 19:50 (relayed): E2E-10 failed, so R2 is open for this row only. Web asks preview for tpl-store always (wizard and the real app's "معاينة التطبيق" button), Arabic honesty text that it is template demo data, a test that fails before and passes after. No backend deploy. Status: DONE-CLAIMED. Frontend PR #13 merged, merge a63566b45799c432c18fae4d6dec0369e7667b0a, CI run 46174675465 green. Published to Cloudflare Pages app-builder-demo at 20:24 [live]: version.txt = a63566b, main.dart.js md5 = 6aed43c535b36da159a6bf2a6e298366, zip md5 950c7de74fdc9abd25f4633c9e94f577. Awaiting Architect review. |
| 2026-11-28 | APK type picker | ACCEPTED as exception R2-UX | At the Owner's request, not P2-K. P2-K stays open. No Phase 2 work before PHASE 1 CLOSED. |
| 2026-11-28 | Decisions | recorded | imageUrl message is English from the backend and the frontend translates the code; D8 confirmed (store only); FE-8 stays in features/admin; features=null is not a problem because the backend rejects an empty value with 400. |
| 2026-11-28 | Dispatch token | replaced (record) | Owner approved 19:53. New fine-grained token binaa-backend-dispatch-ft (frontend repo only; Actions Read and write because workflow dispatch needs write, the spec said read; Contents Read; Metadata Read; expires 2026-12-28) set in the staging env 19:54. Test build e22cc60a SUCCESS 20:09 (run 46173308458). Classic token deleted; Tokens (classic) shows none. Owner confirmed external health at 19:42 (status up). Notes: BB_ENV in the Codespace is stale, after any Codespace stop the new token must be set again; permanent fix is a Codespaces secret, pending the Owner's approval. The vault item "Binaa backend GitHub dispatch token" still holds the dead classic value (left as is by decision). Not verified: classic token behavior after deletion was not tested. |
| 2026-11-28 | R1 | stays OPEN | Until (a) the R1 evidence block in Section 6 is complete and (b) the Owner decides on the classic token "banna backend build dispatch (standing)". |
| 2026-11-28 | E2E-10 | Owner retest (relayed, not reviewed) | Owner reported 2026-11-29 01:39 that the preview works after the Worker. Recorded, not reviewed. |
| 2026-11-28 | R2-PREVIEW-2 | recorded, not reviewed | PR #15, merge 3648c68, CI run 46198743499. DONE-CLAIMED. Evidence in Section 6. |
| 2026-11-29 | R2-UX | exception recorded (Architect update 2, relayed 01:59) | Phone frame and back button, requested by the Owner. PR #16, merge c723e9e, CI run 46201582131, Pages deploy 01:36. Status DONE-CLAIMED until the Section 6 evidence block is reviewed. |
| 2026-11-29 | tpl-store seed | recorded, not reviewed | Data only in Neon (tpl-store), no code change. Evidence in Section 6. |
| 2026-11-29 | Production host | recorded, not reviewed | The live backend runs on the Owner's laptop behind the Worker binaa-api-proxy. Owner decision (Architect update 2, relayed 01:59): hosting stays LOCAL until Phase 2 is finished, TEMPORARY, zero cost, not a fix. A stable host before P2-L. |
| 2026-11-29 | Docs | recorded, not reviewed | docs: add ARCHITECT_HANDOFF in both repos (backend mvp/sprint-1 0f1d897, frontend main 35dc4d3), same blob. |
| 2026-11-29 | pg_dump/restore | no go | The Architect gave no go (update 2). Live DB not touched for this. |
| 2026-11-29 | productImageUrls (store-orders list) | implemented and deployed at the Owner's explicit request, recorded, not reviewed by the Architect | Commits 25215d0a55 and 822547843f on mvp/sprint-1. `mvnw test` 400 tests, 0 failures (local JDK 17). Live 02:23: every order in the list has productImageUrls of the same length as productIds, non-null for the seeded rows. |
| 2026-11-29 | tpl-store seed (live Neon writes) | VERIFIED, no condition left (Architect SYNC update 6) | Owner go confirmed 2026-11-29: the Owner confirmed to the Architect that he gave the explicit go for the tpl-store seed writes and the banner row on the live Neon DB. |
| 2026-11-29 | Store home banner | exception R2-UX (Owner request), status DONE-CLAIMED (Architect SYNC update 6) | The Owner confirmed he requested the banner feature himself. Evidence block in Section 6 (Evidence R2-UX banner on store/home). |
| 2026-11-29 | R2-PREVIEW | VERIFIED (Architect SYNC update 7) | E2E-10 PASS on the Owner's live report (2026-11-29 01:39). |
| 2026-11-29 | R2-PREVIEW-2 | VERIFIED (Architect SYNC update 7) | |
| 2026-11-29 | R2-UX | VERIFIED (Architect SYNC update 7) | The fails-before/passes-after test name is WAIVED by the Architect for speed: Owner live-confirmed, CI green. |
| 2026-11-29 | E2E-10 | PASS (Architect SYNC update 7) | Owner report, live, 2026-11-29 01:39. |
| 2026-11-29 | Web diff c723e9e to c24c893 | accepted as record (Architect SYNC update 7) | Pages serves c24c893 (Section 6, R1 update). |
| 2026-11-29 | Settings PUT 403 in preview | R2 item, FRONTEND ONLY (Architect SYNC update 7) | One small frontend commit with a fails-before/passes-after test, no backend change. Everything else on fix/settings-ar stays frozen as Section 9 P1 and is NOT merged. |
| 2026-11-29 | BE-9 pg_dump/restore | deferred to Phase 2 by the Owner (Architect SYNC update 7) | Hosting stays local until Phase 2 ends (temporary decision, zero cost). |
| 2026-11-29 | T-ORDERS-IMG | VERIFIED | Test fails before, passes after; live checked. |
| 2026-11-29 | R2-UX banner | VERIFIED (exception, Owner request) | D5/D15/D16 shown, 404 tests, parser test in frontend. |
| 2026-11-29 | R2-SETTINGS-PUT | VERIFIED (code and test) | Live check of PUT /settings/{au_} = 200 after publish; if it fails, R2 reopens. |
| 2026-11-29 | R1 | VERIFIED (closed) | Running sha accepted as relayed (not read from the jar). Hosting local = temporary Owner decision. Risk: BinaaBackend scheduled task does not start java. |
| 2026-11-29 | PHASE 1 | PHASE 1 CLOSED | All P0 VERIFIED, E2E-1..10 PASS, R2 items closed. Carry-over: publish of the settings fix, then its live check. |
| 2026-11-29 | R2-SETTINGS-PUT | VERIFIED (live check 200, Architect SYNC update 11) | Deviation accepted: the profile was not touched, its identity comes from CoreConnector. The Phase 1 carry-over (publish of the settings fix, then its live check) is closed. |
| 2026-11-29 | store/home banner | implemented and deployed at the Owner's explicit request, recorded, not reviewed by the Architect | New table store_banners (Hibernate ddl-auto, no Flyway), tpl-store row seeded by SQL; store/home returns banner {imageUrl,title,subtitle,ctaLabel} [live 02:23]; null when a store has no row. |
| 2026-11-29 | Laptop backend restart | recorded, not reviewed | About 02:13 to 02:21 the Worker returned 502 while the laptop backend restarted with the new jar (Tomcat 8081, started in 27 s). It runs from a manual run.ps1 window; the scheduled task BinaaBackend did not start java (state Ready, no process): fix deferred. |
| 2026-11-29 | Protocol amendment (Architect SYNC update 13, relayed 03:38) | Owner/Architect decision, recorded only | Rule 1 in Section 1 now has the Phase 2 line for SMALL tasks (VERIFIED (pre-approved) by the coordinator per PHASE2_TASKS.md Section 0). The new handoff protocol is recorded in PHASE2_TASKS.md Section 0 (E). |
| 2026-11-30 | Evidence archive (a) | VERIFIED (pre-approved, conditions met; coordinator per PHASE2_TASKS Section 0 (B), Architect SYNC 2026-11-30 00:06 relayed) | Docs only. Block 8 lines. Check: 33 of 33 archived blocks found byte-for-byte in the pre-move file, 33 Archived lines each under its own unchanged heading (id) pointing to docs/evidence/ARCHIVE.md. frontend check_rules OK, flutter analyze in app/ 0 issues [live 00:07, plain analyze at the repo root also scans tools/ and reports 2 issues in files this change did not touch]. No AT-/E2E- edit, no live write, no secrets. |
| 2026-11-30 | P2-D-ENFORCE plan (b), rate-limit one-pager (c) | recorded, NOT marked VERIFIED | They are paper plans for BIG work that is NOT OPENED (auth/tenancy path, build pipeline). The frontend lane did not set VERIFIED on them. Block c open questions answered by the Architect: numbers are proposals (final in P2-L), CF-Connecting-IP unconfirmed (measured in P2-L). |

## 9. Backlog after the MVP (not in scope now)

P1 (payment honesty): the orphaned payment screen shows "تم الدفع بنجاح" with no entry point; remove or fix that text when real payment is built.

P0 (Owner, 19:23): live refresh: pull-to-refresh and refresh on screen open in the app and the dashboard (not R2).

DONE, not reviewed (store-orders images): `productImageUrls` on the orders list was implemented and deployed at the Owner's explicit request, recorded, not reviewed by the Architect. Backend mvp/sprint-1 commits 25215d0a55 (DTO) and 822547843f (controller, resolves from products.image_url via the existing mediaOf, so old orders work). Local `mvnw test`: 400 tests, 0 failures. Deployed on the Owner's laptop at about 02:21 and checked live at 02:23 (see Section 8).

DONE, not reviewed (store home banner): a `banner` object on store/home (imageUrl, title, subtitle, ctaLabel), from a per-store row in the new table store_banners, was implemented and deployed at the Owner's explicit request, recorded, not reviewed by the Architect. tpl-store row seeded (Section 6). The dashboard write path for the banner is not built (P1).

P1 (operations): the scheduled task BinaaBackend does not start the backend after a logon or restart; the backend currently runs from a manual run.ps1 window.

P1: stable backend host before the first external customer (P2-L precondition).

P1 (Architect SYNC update 5, point 6): (a) settings screen Arabic localization.

P1: (b) offers strip on the categories screen backed by a real count (today a static strip; the backend has no field for it).

P1: (c) productCount of categories computed from the real product COUNT instead of the stored value (stored values are the seed numbers, for example 124, until a product is saved).

P1 (Architect SYNC update 8): banner write path from the dashboard (the store_banners row is written by hand today).

P1 (Architect SYNC update 8): pg_dump/restore BEFORE the first big schema change in Phase 2 (BE-9 deferred by the Owner). The BinaaBackend scheduled-task item is already in this section (P1 operations), not repeated.

P1 (Architect SYNC update 11): check that the profile tab inside a template preview does not show the Owner's own data (honest display), and fix it if it does.

P1 (Architect SYNC update 11): a fresh browser with no cookies shows "انتهت الجلسة" (session expired) before any login, which is misleading text. Read-only investigation first.

P1 (Architect SYNC update 11): Arabic localization of the settings screen stays on the frozen branch fix/settings-ar (already listed as item (a) above, not duplicated).

P1: Flyway; move `ErrorResponse` to `common`; transaction boundaries and DB constraints for critical rules (single default address); real signing and AAB; payments (Paymob/Stripe) and the store payment step; push notifications; app icon and splash per app; restaurant and booking composition (connectors, factory table entries, `composition-supported.json`); remaining modules scoped by `appId`; web and desktop targets via a `targets` key in `module.yaml`; ERP modules; per-app subscription tiers and limits.

---

## 10. Engineering law (condensed from the Owner's feature-checklist PDF; this file wins on any conflict)

**Backend (Spring Boot, Clean Architecture)**
- Module layers: domain (records, repository interface, plain Service class, XxxException(code, message); NO Spring annotations), data (JpaEntity, Spring Data repo, RepositoryImpl mapping entity<->domain, @Repository/@Transactional only here, adapters for ports), presentation (Controller, @RestControllerAdvice(assignableTypes) handler, DTO records with @Valid), config (XxxBeansConfig wires the Service by hand).
- Routes: /api/v1/<module>/..., JSON camelCase, error body {message, code}. *_NOT_FOUND -> 404, invalid input -> 400, bad/missing JWT -> 401, wrong user -> 403.
- First line of every owner-scoped controller method: OwnershipGuard.requireOwner(callerId, userId); callerId comes from @AuthenticationPrincipal String, never from the body.
- Every permitAll path needs a comment in SecurityConfig with its reason.
- Cross-module access: port in the consumer's domain + @Component adapter in data that uses the other module's repository interface. Never import another module's entity or service. (D7's port in common stays for this sprint under the same adapter rule.)
- Critical rules (for example one default per user) need DB constraints/indexes and a clear transaction boundary, not only a Service check. Declare explicit indexes on filter columns.
- Tests: Service tests with an in-memory repository; controller tests with @SpringBootTest + MockMvc covering 201/400/401/403/404 and round trips.
- No demo seed data on the production path. No Flyway this sprint (ddl-auto=update stays).

**Frontend (Flutter, BLoC/Cubit)**
- Feature package layers: domain/data/presentation + config + module.yaml. A feature never imports another feature: it talks through EventBus events/contracts; shared code lives in core.
- Every feature has an in-memory fake repository; every configuration option declared in module.yaml is honoured in Config. module.yaml and docs/feature-dependencies.json must agree.
- Colors from design tokens, RTL, loading/empty/error states. Honest text: nothing claims a capability that does not exist; no hardcoded customer names (for example "مطعم الشرق") or ids; no secrets in code (only --dart-define at build time).
- flutter analyze: zero issues including info. tools/check_rules.sh must pass.
- Connectors live in app/lib/connectors/, declare requires, and ignore a missing partner without a crash. The generated app never imports builder code.

**Release and infra**
- Any push to the backend main triggers a deploy and burns one of 5 slots per 12 hours. Never call the container restart endpoint (it burns a slot).
- Never put tokens or secrets in the repo, workflow files, or evidence. Cost stays zero.

---

## 11. After this checklist: Phase 2 (Final Platform Vision)

- **Phase 1** is this file: finish the current foundation, fix problems, secure the infrastructure, complete the essential functions of the current version (store template end to end, R1, E2E, R2).
- **Phase 2** is `docs/PLATFORM_VISION.md`: turn the platform into a real Feature-First platform (features are the building blocks, templates are only ready-made bundles of features, the platform understands feature compatibility, dependencies and conflicts before build, and composes real runnable, maintainable, exportable projects).
- **Gate:** Phase 2 starts only after the Architect writes `PHASE 1 CLOSED` in Section 8. Until then no Phase 2 task, no refactor toward Phase 2, no renaming "in preparation".
- **What Phase 1 completion does not mean:** having about 30 features does not make the platform architecturally complete.
- **Storage:** `docs/PLATFORM_VISION.md` lives in the same repos as this file, same content and same sha256 in both. When Phase 2 opens, the coordinator creates `docs/PHASE2_TASKS.md` in the same format as this file and tracks P2 tasks there. This file stays as history (do not delete earlier evidence).
- **Relation to Section 9 (backlog):** the Phase 2 file supersedes the composition-related P1 items (restaurant and booking composition, remaining modules scoped by `appId`, Flyway, targets key, per-app limits). They are executed as P2 tasks, not separately.
- **Until the gate opens**, agents may only do one Phase 2 related thing: copy `docs/PLATFORM_VISION.md` into both repos, commit it as `docs: add PLATFORM_VISION (reference only)`, and report the sha256 in Section 7.
