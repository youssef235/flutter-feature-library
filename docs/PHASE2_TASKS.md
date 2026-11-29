# PHASE2_TASKS.md — Binaa Phase 2: Feature-First platform

Created: 2026-11-29 03:10 by backend agent, at the opening of Phase 2 (Architect SYNC update 8: PHASE 1 CLOSED). Same file and same sha256 in both repos, like `docs/AGENT_TASKS.md`.

- Owner: Youssef. Architect and reviewer: Claude (specs and verification only). Executors: the AI agents; the coordinator pushes.
- Reference: `docs/PLATFORM_VISION.md` (Section 12 holds the task IDs, Section 14 the rules, Section 15 the Owner questions). Protocol: `docs/AGENT_TASKS.md` Section 1 (statuses, evidence blocks, no self-VERIFIED, one commit per task, no secrets). Write in English.
- Standing constraints: tasks open ONE AT A TIME, opened by the Architect. Zero cost. No secrets in the repo. Agents set at most DONE-CLAIMED. No edits to AT-/E2E- tests. No live DB writes without an explicit Owner go. No renames or refactors before the task that asks for them. The Phase 1 store build keeps working.

## 1. Task list (IDs from PLATFORM_VISION Section 12)

| ID | Title | Priority | Depends on | Status |
|----|-------|----------|-----------|--------|
| P2-A | Audit (report only) | P0 | none | VERIFIED (see Section 8) |
| P2-B | Manifest and capability model | P0 | P2-A | DONE-CLAIMED |
| P2-C | Resolver | P0 | P2-B | NOT OPENED |
| P2-D | Backend generalization | P0 | P2-B | NOT OPENED |
| P2-E | Composer v2 | P0 | P2-C | NOT OPENED |
| P2-F | Generic admin | P0 | P2-B, P2-D | NOT OPENED |
| P2-J | Composition CI matrix | P0 | P2-C | NOT OPENED |
| P2-N | Dashboard composer and shell | P0 | P2-E, P2-F | NOT OPENED |
| P2-G | Wizard v2 | P0 | P2-C, P2-E | NOT OPENED |
| P2-H | Convert the existing templates | P0 | P2-E, P2-F | NOT OPENED |
| P2-I | First new neutral features | P0 | P2-E | NOT OPENED |
| P2-K | Branding and outputs | P1 | P2-E | NOT OPENED |
| P2-O | Hosting and delivery bundle | P0 | P2-N, P2-K | NOT OPENED |
| P2-L | Open-platform readiness | P0 before external customers | P2-D | NOT OPENED |
| P2-M | Beta | P0 before general opening | P2-L | NOT OPENED |

Suggested order (PLATFORM_VISION Section 12): A, B, C, D, E, F, J, N, G, H, I, then K, O, L, M.

## 2. Notes recorded per task (Architect review of P2-A, relayed 2026-11-29 03:02 and 03:15; recorded only, not work now, no code change)

- P2-D: the tables profiles, user_settings and notifications have no app_id and are isolated only by the unique au_ user id. Add app_id per the Phase 2 rule (PLATFORM_VISION Section 6, item 1). The same for every restaurant and booking table and for favorite_items, payment_methods and support_messages (D13 retired). Evidence: P2-A, Section 6, items B, D and E.
- P2-B: capability candidates from the duplicated pairs catalog/store, cart/storecart and orders/storeorders (one capability each: item catalog, cart, order with status steps). Evidence: P2-A, Section 6, items C and J.
- P2-D: introduce Flyway and a Postgres lane in CI (today `ddl-auto=update` in `src/main/resources/application.properties` and CI on H2 only), and rehearse pg_dump/restore before the first big schema change. Evidence: P2-A, Section 6, item I; AGENT_TASKS Section 9 P1.

- P2-B (new finding, P2-A frontend half): the tools `check_dependencies.py` do not compare `module.yaml` with `feature-dependencies.json`. The manifest task must close this gap (one source, generated compatibility files, consistency test).
- P2-F (new finding): the `features/admin` package is not neutral: 6 files mention the store. The generic admin must remove them.
- P2-E, P2-G, P2-H (new finding): template branches in Dart, as in the frontend half of the P2-A report: `main.dart` (`_groupOf`, `_ensureGroup`), `shell/preview_shell.dart` (`previewTabs`), `apps_store.dart`, `app_pages.dart`, `preview_session.dart` (`appIds`), `restaurant_config.dart`, `build_config.dart`, `store_connector.dart`, `generated_app.dart`, `tools/gen_app.sh`, `tools/build_web_generated.sh`. Paths as the coordinator relayed them; the backend lane did not read these files.
- P2-D: app_id for profile, settings and notifications (already recorded above).

## 6. Evidence blocks

### Evidence P2-A Audit  (status: DONE-CLAIMED, report only, no code, no rename, no refactor)
Scope: backend repo `app-builder-backend`, branch mvp/sprint-1, read from the code at HEAD (running jar 373ac9e). Paths are relative to `src/main/java/com/youssef235/appbuilder/` (call it `M/`) unless they start with `docs/`, `src/` or `.github/`. FRONTEND: the backend lane did not read the frontend repo files; frontend facts below come from `docs/feature-dependencies.md` and are marked [fe-unread]. The frontend lane should confirm them.
A. Inventory. 28 backend packages (`M/*`). Entity tables: 41 (counted by `@Table`). Features in `docs/feature-dependencies.md`: 6 shared (auth, profile, settings, notifications, theme_mode, admin), 9 restaurant (catalog, cart, orders, favorites, rating, addresses, coupons, loyalty, support), 7 store (store_catalog .. store_support), 8 booking (booking_catalog, booking_flow, my_bookings, booking_reminders, booking_rating, booking_search, booking_branches, booking_chat). Templates: 3 presets in `docs/feature-dependencies.md` (restaurant, store, bookings).
B. Neutral already (no template meaning in code): auth (`M/auth`), appusers (`M/appusers`, app_id on `app_users`), profile (`M/profile`), settings (`M/settings`), notifications (`M/notifications`). Caveat: profile, settings, notifications tables have no app_id; they are keyed by user id and an au_ id is unique, so isolation holds by id only (`M/profile/data/ProfileJpaEntity.java`, `M/settings/data/SettingsJpaEntity.java`, `M/notifications/data/NotificationJpaEntity.java`). theme_mode and admin have no backend module [fe-unread for the frontend side].
C. Template-specific, built per app type (duplicated shape): restaurant `M/catalog`, `M/cart`, `M/orders`, `M/ratings`, `M/addresses`, `M/loyalty`; store `M/store`, `M/storecart`, `M/storeorders`, `M/coupons`, `M/storeadmin`; booking `M/bookingcatalog`, `M/bookings`, `M/bookingsearch`, `M/bookingbranches`, `M/bookingchat`, `M/bookingreminders`, `M/bookingreviews`. Pairs with the same capability and two modules: catalog vs store, cart vs storecart, orders vs storeorders (capability candidates: item catalog, cart, order with status steps).
D. Split needed (shared module, store-only gate): favorites (`M/favorites/presentation/FavoritesController.java` gated store_favorites), payments (`M/payments/presentation/PaymentsController.java` gated store_payment), support (`M/support/presentation/SupportController.java` gated store_support). Their tables have no app_id: favorite_items, payment_methods, support_messages (decision D13, `docs/AGENT_TASKS.md` Section 3). They are in the BOTH route list (`M/common/security/RouteClassPolicy.java`). Coupons exist twice: store coupons_v2/coupon_uses_v2 with app_id (`M/coupons/data/CouponJpaEntity.java`) and a separate restaurant coupon policy in `M/cart/domain/CouponPolicy.java`.
E. Shared tables without app_id (28 entity files show no appId field; two of them, users and user_apps, are platform tables where that is correct): all restaurant and booking tables (carts, cart_entries, catalog_*, orders, order_ratings, saved_addresses, loyalty_*, booking_*, bookings, booking_days) plus favorite_items, payment_methods, support_messages, notifications, profiles, user_settings. Store tables have app_id: store_categories, store_products, store_reviews, store_cart_entries, store_cart_coupons, store_orders, store_banners, coupons_v2, coupon_uses_v2, app_users. Restaurant and booking routes are closed to app tokens (D16, `M/common/security/RouteClassPolicy.java`), so only owner tokens reach them.
F. Hard-coded template and app names in Java: `M/apps/domain/AppsService.java:127` (`"store".equals(app.template())`), `M/apps/data/TemplateAppsInitializer.java:19` (STORE_TEMPLATE_ID tpl-store) and `:21` (ALL_STORE_FEATURES), `M/store/data/DemoStoreSeeder.java:16` (APP_ID tpl-store), `M/coupons/data/CouponCatalogSeeder.java:22` (STORE_TEMPLATE_APP), `M/coupons/domain/Coupon.java:18` (KIND_STORE), `M/appusers/domain/AppUsersService.java:12` (TEMPLATE_PREFIX "tpl-", preview). Three other seeders hard-code content: `M/catalog/data/DemoCatalogSeeder.java`, `M/bookingcatalog/data/DemoBookingSeeder.java`, `M/bookings/data/DemoBookingsSeeder.java`.
G. Hard-coded content in services (not in the DB): `M/bookingsearch/domain/BookingSearchService.java` (search venues), `M/bookingbranches/domain/BookingBranchesService.java` (branches), loyalty tiers in `M/loyalty/domain/LoyaltyOverview.java`, shipping methods (Aramex 45, Bosta 65) in `M/storecart/domain/ShippingMethod.java` (`docs/backend-audit-2026-11-27.md` finding 2, which is open for restaurant and booking content).
H. Gate and tenancy: `@RequiresFeature` is on 7 controllers (store, storecart, storeorders, coupons, payments, favorites, support); `M/storeadmin/presentation/StoreAdminController.java` has `@NoFeatureGate` (owner tokens only). The 13 restaurant and booking controllers have neither, because app tokens never reach them. The gate reads the app's features from one comma string: `M/apps/data/UserAppJpaEntity.java` (fields template, features, configJson); there is no blueprint record. Dependency validation: `M/apps/domain/FeatureDependencies.java`.
I. DB and tests: `src/main/resources/application.properties:6` has `ddl-auto=update`; no Flyway (not in `pom.xml`). CI (`.github/workflows/test.yml`) runs on H2 only, no Postgres lane. Live DB is Postgres (Neon), so every column change is first proven on live.
J. Capability candidates (backend evidence): tenancy by token (`M/common/security/TenantContext.java`); item catalog with categories and media (`M/store`, `M/catalog`); cart and checkout (`M/storecart`, `M/cart`); order with status steps (`M/storeorders`, `M/orders`); coupons (`M/coupons`); favorites (`M/favorites`); support chat and booking chat (`M/support`, `M/bookingchat`); payment methods (`M/payments`); reviews and ratings (`M/store`, `M/ratings`, `M/bookingreviews`); scheduling slots (`M/bookings`, `M/bookingcatalog`); venues and branches (`M/bookingbranches`); search (`M/bookingsearch`); loyalty (`M/loyalty`); home banner (`M/store/data/StoreBannerJpaEntity.java`); notifications, profile, settings.
K. Not audited: frontend feature folders and `module.yaml` files [fe-unread]; the platform app and wizard; `docs/feature-dependencies.json` (not present in the backend repo). Open facts for the frontend lane: which of the 30 feature packages are neutral in code, and where template names are branched in the Dart code.
Out-of-scope edits: none.

## 7. Questions for the Architect (agents write here)

- None yet. PLATFORM_VISION Section 15 questions stay with the Owner; none blocks P2-A.

## 8. Review log (Architect writes here)

| Date | Task | Verdict | Notes |
|------|------|---------|-------|
| 2026-11-29 | P2-A | DONE-CLAIMED by the backend agent | Report in Section 6. Awaiting Architect verification. |
| 2026-11-29 | P2-A | VERIFIED (both halves, backend and frontend; relayed 03:15) | Architect verdict as relayed by the coordinator. |
| 2026-11-29 | Phase 1 carry-over | closed (Architect SYNC update 11, relayed 03:28) | R2-SETTINGS-PUT VERIFIED; row in AGENT_TASKS Section 8. |

## 9. Backlog

- Frontend half of the P2-A audit (see Section 6, item K).
- Carried from AGENT_TASKS Section 9 (Architect SYNC update 11): verify that the profile tab inside a template preview does not show the Owner's own data and fix it if it does; investigate (read-only first) why a fresh browser with no cookies shows "انتهت الجلسة" before any login. Arabic settings localization stays on the frozen branch fix/settings-ar.

## P2-B evidence (frontend, 2026-11-29, DONE-CLAIMED)
- Schema `docs/feature.manifest.schema.json`, capability catalog `docs/capabilities.json` (31 concrete, 3 abstract: item_catalog, shopping_cart, order_lifecycle; 1 dashboard: dashboard_statistics), 30 `features/*/feature.manifest.json`.
- `module.yaml` (30) and `docs/feature-dependencies.json` are generated by `tools/manifests.py --write`. The JSON is byte-identical to before; every module.yaml parses to the same data as before (30/30).
- `tools/check_rules.sh` (so CI) validates all manifests and fails when a generated file differs. `tools/test_manifests.sh` runs 10 tampered copies that must be rejected (CI rules job).
- Full `admin` block schema defined. Declared for store_catalog and store_orders only; the other 28 say `not_declared` with a reason. Same for surfaces, backend, data, integrations, quality (not in the old files, not invented).
- app: flutter analyze 0, 402 tests green, check_rules OK, composition matrix 3/3 OK. No code under lib/ changed.
