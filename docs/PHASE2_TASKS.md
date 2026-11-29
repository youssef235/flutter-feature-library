# PHASE2_TASKS.md — Binaa Phase 2: Feature-First platform

Created: 2026-11-29 03:10 by backend agent, at the opening of Phase 2 (Architect SYNC update 8: PHASE 1 CLOSED). Same file and same sha256 in both repos, like `docs/AGENT_TASKS.md`.

- Owner: Youssef. Architect and reviewer: Claude (specs and verification only). Executors: the AI agents; the coordinator pushes.
- Reference: `docs/PLATFORM_VISION.md` (Section 12 holds the task IDs, Section 14 the rules, Section 15 the Owner questions). Protocol: `docs/AGENT_TASKS.md` Section 1 (statuses, evidence blocks, no self-VERIFIED, one commit per task, no secrets). Write in English.
- Standing constraints: tasks open ONE AT A TIME, opened by the Architect. Zero cost. No secrets in the repo. Agents set at most DONE-CLAIMED. No edits to AT-/E2E- tests. No live DB writes without an explicit Owner go. No renames or refactors before the task that asks for them. The Phase 1 store build keeps working.

## 0. Protocol amendments (Owner decisions 2026-11-29)

Recorded from the Architect SYNC updates 12 and 13 as relayed by the coordinator (03:40). Record only, no code. Text below is the relayed text.

**(A) PARALLEL LANES** (replaces "one task open at a time"; now ONE PER LANE).
- Frontend lane: P2-B (scope unchanged).
- Backend lane: P2-D part 1 only: (a) introduce Flyway with a baseline migration equal to the CURRENT schema; (b) a Postgres test lane in CI (service container, zero cost) running the existing suite incl. AT-1..AT-7; (c) the app starts on an empty Postgres and on a Postgres holding the old schema. NOT in this task: new app_id columns, blueprint storage, app_managers. HARD LIMITS: no change to the live Neon DB, no deploy, no restart. Flyway reaches the live DB only after (1) a pg_dump/restore rehearsal and (2) an explicit Owner "go". This task is BIG (Architect reviews).

**(B) REVIEW TIERS.**
SMALL = pre-approved. The coordinator may mark VERIFIED (pre-approved, conditions met) in Section 8 ONLY IF ALL hold: Section 6 block (max 15 lines); a test that fails before and passes after (or a doc-only change); counts at HEAD; analyze 0 and check_rules OK on the frontend; no out-of-scope edits; no AT-/E2E- edits; no live write; no secrets. SMALL = bug fixes for a failed row, Section 9 P1 items, docs, design briefs, test-only commits.
BIG = only the Architect sets VERIFIED: anything that changes the DB schema, the build pipeline or workflow, auth/tenancy/gates, or a live deploy; plus P2-B, P2-C, P2-D, P2-E, P2-F, P2-G, P2-H, P2-I, P2-N, P2-O. If unsure, treat it as BIG. One complete message per task: all blocks in Section 6 format, self-checked before sending.

**(C) TOKEN.** Owner creates it; never asked per push. Fine-grained, frontend repo only, Contents + Pull requests read/write, NO admin, NO other repos, expiry 7 days, stored in the vault only (never in a repo, workflow, evidence or message). Work on branches, PR with CI green, no direct push to main. NOT covered: backend repo pushes (still need the Owner's approval) and the Cloudflare Pages deploy token (temporary, deleted after use). At expiry or when work pauses: delete it and confirm 401.

**(D) DESIGN BRIEFS** (SMALL, doc-only, start now): one page each for calendar, services, content (pages/news) per PLATFORM_VISION Section 8.2. Direction from the Owner: the platform must cover EVERY kind of app idea, so prioritize by REUSE value, not by one app type. No code, no renames. Briefs are in Section 5 below.

**(E) HANDOFF PROTOCOL (update 13).**
- The handoff package is updated ONLY when the Owner asks for a handoff package (a new chat), not at every SYNC.
- Same rules as the previous handoff file: at most 150 lines, Egyptian Arabic, no secrets, the same commit message, the same sha in both repos.
- Attachments are now 4: `ARCHITECT_HANDOFF.md`, `AGENT_TASKS.md`, `PHASE2_TASKS.md`, `PLATFORM_VISION.md`.
- Handoff sections C, F, H and I must show: the current paths, the review levels, the token rules, and the Phase 2 status.
- At that update the old line "Phase 2 locked until PHASE 1 CLOSED" must be deleted.
- Opening text of the new handoff (relayed by the coordinator 03:44 to be recorded now, used at the first handoff update; the old line "Phase 2 locked until PHASE 1 CLOSED" is deleted at that update). No handoff package is built now:

> إنت Claude بتشتغل Architect ومراجع لمشروع Binaa (منصة بناء تطبيقات: Flutter library + Spring Boot backend). ما بتكتبش كود. بتكتب specs وقرارات، وبتراجع evidence، وبتحط الحالات VERIFIED أو REJECTED للمهام الكبيرة. الـ agents (coordinator واحد بيوزّع على backend وfrontend) بينفذوا بس، والـ Owner (Youssef) بينقل الرسايل بينكم. المرجع الوحيد AGENT_TASKS.md و PHASE2_TASKS.md؛ لو الحزمة اختلفت معاهم، الملفات تكسب وقول على الاختلاف. Phase 1 اتقفل (PHASE 1 CLOSED). Phase 2 شغالة حسب PHASE2_TASKS.md، وقواعد التوازي والمراجعة (Section 0) ملزمة. الـ coordinator بيعلّم المهام الصغيرة VERIFIED (pre-approved) بالشروط، وإنت بتراجع الكبيرة بس. ما تقبلش 'خلص' من غير evidence حسب Section 6، والملخصات مش evidence. اتكلم بالمصري، واكتب رسايل الـ agents جاهزة للنسخ في كتلة كود. ابدأ بمراجعة الملفات وقول: الحالة، والمفتوح، ونسبة التقدم، والرسالة الجاية للـ coordinator.

## 1. Task list (IDs from PLATFORM_VISION Section 12)

| ID | Title | Priority | Depends on | Status |
|----|-------|----------|-----------|--------|
| P2-A | Audit (report only) | P0 | none | VERIFIED (see Section 8) |
| P2-B | Manifest and capability model | P0 | P2-A | DONE-CLAIMED (frontend lane, BIG: Architect reviews; evidence in Section 6) |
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

## 5. Design briefs (SMALL, doc-only; PLATFORM_VISION Section 8.2 format; no code, no renames)

Ordered by reuse value. Each brief names three different app ideas so none is a template detail.

### 5.1 `calendar` (scheduling base, reuse: highest)
- **Problem:** an owner and their users need a shared view of time: what is happening, when, and what is free.
- **Provides:** `time-slots` (list free/busy by day and range), `events-feed`, `reminders` request. **Requires:** `identity`. Optional: `notifications`.
- **Events:** `slot.reserved`, `slot.released`, `event.created`, `event.updated`, `event.cancelled`.
- **Settings:** timezone, week start, slot length, opening hours per weekday, lead time, max days ahead.
- **Surfaces:** user: month/week/day view, event detail. Manager: availability editor, event list, create/edit/cancel.
- **Backend:** `calendar_events(app_id, id, title, starts_at, ends_at, status, capacity)`, `availability_rules(app_id, weekday, from, to)`, `exceptions(app_id, date, closed)`. Times stored UTC, shown in the app timezone.
- **Admin:** today and next-7-days widget, availability editor, cancel with reason.
- **Three apps:** clinic or salon appointments; gym or class schedule; event or community meetups.

### 5.2 `services` (what is offered, reuse: high)
- **Problem:** owners list what they offer (a bookable or quotable thing) with a price or "ask", duration and options.
- **Provides:** `service-list`, `service-detail`. **Requires:** `identity`. Optional: `calendar` (booking), `media` (photos), `payments` (later).
- **Events:** `service.viewed`, `service.requested`.
- **Settings:** currency display, price mode (fixed, from, ask), categories on/off, request form fields.
- **Surfaces:** user: list by category, detail, request or book button. Manager: CRUD, reorder, hide, photos.
- **Backend:** `services(app_id, id, name, description, duration_min, price_minor, price_mode, category_id, active, sort)`, `service_requests(app_id, id, service_id, user_id, note, status)`. Same shape idea as `catalog` items; the audit (P2-A) decides whether both sit on one neutral item model.
- **Admin:** requests inbox with status, top-requested services widget.
- **Three apps:** barber or salon; home repair or freelancer portfolio; tutoring or coaching.

### 5.3 `content` (pages and news, reuse: high)
- **Problem:** owners publish information that is not a product: about, policies, offers, news, FAQs.
- **Provides:** `pages` (static, by slug), `posts` (dated feed). **Requires:** none. Optional: `media`, `notifications` (new post).
- **Events:** `post.published`, `page.updated`.
- **Settings:** home feed length, show dates, allow sharing, languages (RTL aware).
- **Surfaces:** user: feed, post detail, page by slug. Manager: rich-text-lite editor (headings, paragraphs, image), publish/unpublish, schedule.
- **Backend:** `content_pages(app_id, slug, title, body, updated_at)`, `content_posts(app_id, id, title, body, image_url, published_at, status)`. Body is sanitized text with a small block format, no raw HTML.
- **Admin:** drafts and published counts, last published.
- **Three apps:** restaurant or shop announcements; school or mosque or club news; local business info site.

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

### Evidence design briefs D-calendar, D-services, D-content  (status: DONE-CLAIMED, SMALL, doc-only)
- Change: Section 5 of this file, three briefs (5.1 calendar, 5.2 services, 5.3 content), PLATFORM_VISION Section 8.2 format.
- Each brief has: problem, provides/requires, events, settings, surfaces, backend model, admin needs, three different app ideas.
- Ordered by reuse value; no app type is the base. services notes the open question whether it shares one item model with `catalog` (P2-A decides).
- Doc-only: no code, no rename, no test needed (no behaviour changes). Counts at HEAD, analyze and check_rules: not applicable, not run.
- Out-of-scope edits: none. AT-/E2E- edits: none. Live write: none. Secrets: none.
- Files: docs/PHASE2_TASKS.md only (same sha256 in both repos, see the sha in the coordinator report).

### Evidence P2-B  (status: DONE-CLAIMED, frontend lane, BIG; source: the frontend agent's report as relayed by the coordinator at 03:42; not re-run by the backend agent)
- Pull request #20 (`p2b-manifests`) merged into frontend `main`: merge commit `d653e3d` (content `95b82d7` after rebase).
- CI on the PR: run 46212133191 success (rules + composition + test for all packages), as relayed.
- `ci.yml` unchanged. No Pages deploy.
- [live, read by the backend agent] the push run on main, 46212363977 (commit d653e3d, ci #65): Success, 30/30 jobs completed (read 03:44; at 03:42 it was still running).
- Awaiting Architect verification (BIG). The coordinator does not mark it VERIFIED.

### Plan P2-D part 1 (BIG; plan only, execution NOT started; awaiting Architect review)

Facts (src): `application.properties` has `ddl-auto=update` and a Postgres URL; tests run on H2; `src/test/resources/old-schema-categories.sql` exists; the repo has no `.github/workflows` folder (a `test.yml` sits at the repo root).
1. Add `flyway-core` plus the Postgres module. Baseline `V1__baseline.sql` generated from the CURRENT schema (dump of an empty Postgres after the app creates it, schema only).
2. `spring.flyway.baseline-on-migrate=true`, `baseline-version=1`: an existing database is stamped, not rewritten. For the empty lane V1 runs. `ddl-auto` changes from `update` to `validate` only after the lane is green. This is a schema/pipeline change and is BIG.
3. CI: new workflow with a `postgres:16` service container (free, no card). Profile `pg-test` points the existing suite at it. Runs all tests including AT-1..AT-7. The H2 lane stays as is.
4. Lane (c), empty: start the app on an empty Postgres, check `/api/v1/health` and the Flyway history table.
5. Lane (c), old schema: load a schema-only dump of the pre-Flyway live shape (taken from the test snapshot, never from live Neon), start the app, check health plus one AT smoke.
6. Evidence: Section 6 block with test counts on both lanes, the baseline file sha256, and the CI run id.
7. HARD LIMITS: no change to live Neon, no deploy, no restart, no AT-/E2E- edits.
8. Live DB is reached only after a pg_dump/restore rehearsal (restore into a scratch Postgres, start the app on it, run the suite) and an explicit Owner "go".
9. Open question for the Architect: baseline from a dump of the live schema (read-only `pg_dump -s`, needs the Owner go) or from the Hibernate-generated schema (no live contact). Proposed: the Hibernate-generated one.
10. Not in this task: new `app_id` columns, blueprint storage, `app_managers`.

## 7. Questions for the Architect (agents write here)

- None yet. PLATFORM_VISION Section 15 questions stay with the Owner; none blocks P2-A.

## 8. Review log (Architect writes here)

| Date | Task | Verdict | Notes |
|------|------|---------|-------|
| 2026-11-29 | P2-A | DONE-CLAIMED by the backend agent | Report in Section 6. Awaiting Architect verification. |
| 2026-11-29 | P2-A | VERIFIED (both halves, backend and frontend; relayed 03:15) | Architect verdict as relayed by the coordinator. |
| 2026-11-29 | Protocol amendments (updates 12+13, relayed 03:40) | recorded | Section 0 (A to E), Section 5 design briefs (calendar, services, content), P2-D part 1 plan in Section 6 awaiting Architect review. Coordinator does not mark any BIG task VERIFIED. |
| 2026-11-29 | D-calendar, D-services, D-content (design briefs) | VERIFIED (pre-approved) by coordinator (per Section 0 (B), relayed 03:45) | SMALL, doc-only; Section 6 block present; no frontend code so analyze/check_rules not applicable; no out-of-scope edits; no AT-/E2E- edits; no live write; no secrets. |
| 2026-11-29 | P2-B | DONE-CLAIMED (relayed 03:42) | PR #20, merge d653e3d, PR CI run 46212133191 success. Block in Section 6. Awaiting Architect verification. |
| 2026-11-29 | Phase 1 carry-over | closed (Architect SYNC update 11, relayed 03:28) | R2-SETTINGS-PUT VERIFIED; row in AGENT_TASKS Section 8. |

## 9. Backlog

- Frontend half of the P2-A audit (see Section 6, item K).
- Carried from AGENT_TASKS Section 9 (Architect SYNC update 11): verify that the profile tab inside a template preview does not show the Owner's own data and fix it if it does; investigate (read-only first) why a fresh browser with no cookies shows "انتهت الجلسة" before any login. Arabic settings localization stays on the frozen branch fix/settings-ar.
