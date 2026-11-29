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

## 0b. Owner scope additions (Architect SYNC update 15, relayed 04:01)

Recorded only. All 13 rows: status NOT OPENED, tier BIG. Nothing is opened. Costs (payment fees, Apple account, macOS) are the customer's, on the customer's accounts. The platform must in the end cover every kind of app idea.
- Round 1 (start after P2-I): OS-PAY, OS-IOS, OS-DESK, OS-ERP, OS-PUBLISH-KIT. Note: per Section 0c, P2-I2 REPLACES the row OS-PAY.
- Round 2 (order not decided; the Architect asks the Owner when P2-I closes): OS-PUSH, OS-WL, OS-PLAN, OS-I18N, OS-ROLES, OS-BACKUP, OS-DESIGN-AI.

| Status | Tier | Row (relayed text) |
|---|---|---|
| NOT OPENED | BIG | OS-PAY    Real payments. Each app uses its OWNER's own merchant account (Paymob/Stripe); the platform never touches app money; keys stored server-side per app, never in the app or repo. Design brief first. Depends on P2-D, P2-E. |
| NOT OPENED | BIG | OS-IOS    iOS target, DECISION: same model as Google Play (no macOS runner on the platform). The platform delivers iOS-ready source and a guided publishing kit; the customer builds, signs and uploads on his own Mac and Apple account. (Architect's reading of "same decision as Google Play"; the Owner corrects if wrong.) |
| NOT OPENED | BIG | OS-DESK   Desktop target (Windows, macOS), later. |
| NOT OPENED | BIG | OS-ERP    ERP modules (inventory, invoices, accounting) as neutral features via manifests; design briefs first; depends on P2-I proving the model. |
| NOT OPENED | BIG | OS-PUBLISH-KIT (replaces "automatic upload to stores") A guided publishing assistant for Google Play and App Store. NO automatic upload and the platform holds NO customer store keys or accounts. Contents: detailed step-by-step instructions, screenshots generated from the app at the required store sizes (method to be designed, zero cost), drafted listing text and description, every data field the stores ask for in a copy-ready page (copy button per field), and links that open the relevant console pages. Two honesty rules, binding: (1) a link can open a console page but CANNOT fill its form without the customer's credentials, so data is shown copy-ready, never claimed as auto-filled; (2) store requirements change: every instruction cites an official source and shows a "last verified" date. Privacy-policy and data-safety drafts are marked as the customer's responsibility. Relation to AAB signing stays in P2-K (the keystore belongs to the customer; the Architect decides the signing model there). |
| NOT OPENED | BIG | OS-PUSH   Real push notifications per app (customer's own project/keys). |
| NOT OPENED | BIG | OS-WL     White-label: custom domain and full identity per customer; depends on P2-O (hosting) and per-app CORS origins. |
| NOT OPENED | BIG | OS-PLAN   Subscriptions and plans for platform customers. DECISIONS: pricing model decided LATER, the platform is FREE for now. When opened, collection supports BOTH manual (bank transfer or wallet) at the start AND Stripe/Paymob on the platform's own account (processing fees are a platform cost; revisit at pricing time). The Phase 1 restriction on pricing/subscription code STAYS until the Architect opens this item. No code now. |
| NOT OPENED | BIG | OS-I18N   Multi-language and multi-currency in generated apps (manifest settings, RTL kept). |
| NOT OPENED | BIG | OS-ROLES  Roles and team per app (builds on app_managers.role from P2-D). |
| NOT OPENED | BIG | OS-BACKUP Backup and data export for the customer (also a source-export companion); needs the Postgres rehearsal knowledge from P2-D. |
| NOT OPENED | BIG | OS-DESIGN-AI Design assistant (UI/UX only). DECISION: uses a FREE AI (zero cost kept). Binding conditions: (1) reads and edits ONLY the generated design layer: design tokens, theme, assets, screen layouts; no access to domain, data, backend, DB, tokens, env or user data; isolation is STRUCTURAL: P2-E must generate a separate design layer with a path allow-list, enforced by tool permissions and by tools/check_rules.sh, not by prompt instructions alone. (2) Works on an isolated copy; output is a diff; no direct writes. (3) Nothing is applied without the app owner's approval of the diff. (4) Every change must pass flutter analyze, tests and check_rules, else rejected automatically. (5) Full audit log of files read and edited. (6) No network except the model call itself. (7) The model sits behind an ADAPTER so the free provider can be replaced without touching the platform; before opening, the Architect reviews the provider's data-use terms and the Owner picks the provider. (8) Opens only after P2-E (design layer) and P2-G (wizard). |
| NOT OPENED | BIG | OS-UI-PLATFORM (relayed by the coordinator 05:15 from the Owner voice note 05:14; recorded only) Usability of the platform itself: clear, easy, modern. Priority: web and large screens, with a modern layout at any size. The mobile preview frame is embedded inside the same screen as the "معاينة التطبيق" button instead of a separate tab. Lane: frontend. Role in the order: after the P1 checks. |

## 0c. Execution order v1 (Owner ranking, 2026-11-29; Architect SYNC update 16, relayed 04:01)

Recorded only. No item is opened by this section.

FIRM (up to P2-I): 0. Running now: frontend P2-B; backend P2-D part 1; design briefs (calendar, services, content) + a payments brief. 1. P2-C Resolver, in parallel with the rest of P2-D (blueprint storage, app_id on every table, app_managers + MANAGER route class, per-app encrypted secrets store for merchant keys, Flyway on the live DB only after pg_dump rehearsal + explicit Owner "go"). 2. P2-E Composer v2 (must generate a separate design layer, see OS-DESIGN-AI condition 1), then P2-F generic admin. 3. P2-I split into four BIG tasks, in this order: P2-I1 services; P2-I2 real payments (this REPLACES row OS-PAY; each app uses its owner's merchant account, sandbox-tested at zero cost; starts only after the per-app secrets store exists); P2-I3 calendar/bookings; P2-I4 content (pages, news). Each ships with manifest, backend module, admin block, tests, goldens, Definition of Done, and is combined in at least two app ideas. P2-J (CI matrix) runs in parallel with P2-I1.

PROVISIONAL (after P2-I; the Architect re-confirms with the Owner when P2-I2 closes): 4. P2-N dashboard composer, P2-G wizard v2, P2-H convert existing templates. 5. P2-K branding/AAB/web, P2-O hosting + delivery bundle. 6. App features: OS-PUSH, OS-ROLES, OS-ERP, OS-I18N (in this order). 7. Platform items: OS-PUBLISH-KIT, OS-DESIGN-AI, OS-WL, OS-BACKUP. 8. OS-IOS, OS-DESK, OS-PLAN. 9. P2-L open-platform readiness (a stable backend host is decided BEFORE it), then P2-M Beta.

RULES: Blocked-item rule: if an item waits on a decision (OS-PLAN on pricing, OS-DESIGN-AI on the AI provider), SKIP to the next item and report it; never idle. Architect adjustments (Owner may veto): (a) "UI strings as keys, not hard-coded in code" becomes part of P2-B and of the Feature Definition of Done NOW (cheap now, costly to retrofit when OS-I18N arrives). Add it to the manifest schema (string keys, ar/en). (b) The payments design brief starts early; P2-I2 implementation waits for the per-app secrets store. (c) P2-I is four tasks, each reviewed separately. Each item keeps its tier (BIG) and the Section 0 review rules.

Note (coordinator): adjustment (a) touches P2-B, which is already DONE-CLAIMED and in Architect review. No code was touched. The Architect decides whether (a) reopens P2-B or becomes a follow-up.

## 0d. Token register (names and expiry only, never values)

Recorded from the coordinator relay at 04:14 and Architect SYNC update 19 (OWNER ITEM). No secret is stored here.

| Token | Scope | Expires | At expiry |
|---|---|---|---|
| `ffl-p2b-temp` (GitHub fine-grained, frontend repo only) | Contents + Pull requests read/write, no admin, no other repos | Sun 2026-12-06 01:35:13 UTC (03:35 Cairo), read from the `github-authentication-token-expiration` header of a live request | Delete it on GitHub, confirm it returns 401, remove it from the vault |

## 1. Task list (IDs from PLATFORM_VISION Section 12)

| ID | Title | Priority | Depends on | Status |
|----|-------|----------|-----------|--------|
| P2-A | Audit (report only) | P0 | none | VERIFIED (see Section 8) |
| P2-B | Manifest and capability model | P0 | P2-A | VERIFIED (Architect SYNC update 19: PR #20 + PR #21 as one package, no reopen; conditions in Section 8) |
| P2-C | Resolver | P0 | P2-B | OPENED (BIG, Architect decision relayed 2026-11-29 14:32); STEP 1 = resolver-vectors.json in review, no Dart code before the Architect accepts it |
| P2-D | Backend generalization | P0 | P2-B | IN PROGRESS (backend lane, side branch p2d-flyway, local verification since 10:09). DONE-CLAIMED, awaiting the Architect: part 1, part 2 steps 1 and 2, batch 1, step 3 M1 to M3 (M3 approved 14:32), step 4 S1 (PRELIMINARY). Live Flyway and PR #1 merge wait for the pg_dump rehearsal and the Owner go (see Section 6) |
| P2-E | Composer v2 | P0 | P2-C | NOT OPENED |
| P2-F | Generic admin | P0 | P2-B, P2-D | NOT OPENED |
| P2-J | Composition CI matrix | P0 | P2-C | NOT OPENED |
| P2-N | Dashboard composer and shell | P0 | P2-E, P2-F | NOT OPENED |
| P2-G | Wizard v2 | P0 | P2-C, P2-E | NOT OPENED |
| P2-H | Convert the existing templates | P0 | P2-E, P2-F | NOT OPENED |
| P2-I | First new neutral features | P0 | P2-E | IN PROGRESS, backend only, PRELIMINARY (Architect 14:32: accepted as backend-only, no SV3, manifest and admin block wait for P2-E). DONE-CLAIMED: I1 SV1 and SV2 (Section 6) |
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

### 5.4 `payments` (money in, per app owner; reuse: highest after identity) [brief only, implementation waits for the per-app secrets store]
- **Problem:** an app owner must take real money from the app's users into the OWNER's own merchant account. The platform never touches app money.
- **Provides:** `checkout` (create a payment for an amount and a reference), `payment-status`, `refund-request`. **Requires:** `identity`, an item source (`catalog`, `services`, or `bookings`), per-app secrets store (P2-D). Optional: `orders`, `notifications`.
- **Events:** `payment.created`, `payment.succeeded`, `payment.failed`, `payment.refunded`. Owners of other features listen; they never call a provider.
- **Settings:** provider (Paymob or Stripe, via an adapter), currency, accepted methods, test or live mode, success and cancel return paths. Keys are NOT settings: they live in the per-app encrypted store, server-side only.
- **Surfaces:** user: pay button, pending/success/failed screen, receipt. Manager: provider connect form (write-only key fields), payment list with status, refund action.
- **Backend:** `payments(app_id, id, reference_type, reference_id, amount_minor, currency, status, provider, provider_ref, created_at)`, `payment_events(app_id, payment_id, type, at)`. Webhook endpoint per app with signature check. Provider behind an adapter port (Section 10 law: ports and adapters), a fake adapter for tests.
- **Admin:** revenue-today and failed-payments widgets, refund with reason, test/live badge.
- **Zero cost:** built and tested on provider sandboxes and the fake adapter only; no live merchant account, no card.
- **Out of scope:** platform subscriptions (OS-PLAN, still restricted), payouts, invoices.
- **Three apps:** store checkout; salon or clinic booking deposit; course, event or membership fee.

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

### Evidence design brief D-payments  (status: DONE-CLAIMED, SMALL, doc-only)
- Change: Section 5.4 of this file, one page, Section 5 format (problem, provides/requires, events, settings, surfaces, backend, admin, three apps), reuse-first.
- Key points: owner's own merchant account (Paymob/Stripe) via an adapter; keys only in the per-app encrypted secrets store; webhook per app; fake adapter and sandboxes only (zero cost).
- Implementation (P2-I2) waits for the secrets store (Section 0c (b)); this brief opens nothing.
- Doc-only: no code, no rename, no test needed. Counts at HEAD, analyze, check_rules: not applicable, not run.
- Out-of-scope edits none; AT-/E2E- edits none; live write none; secrets none; PLATFORM_VISION.md untouched.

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

### Evidence P2-D part 1  (status: DONE-CLAIMED, backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~04:50; markers: [live] I ran it, [src] source page, [unproven] not checked)

Authority: work done under the Owner's general permission (WhatsApp voice note 04:31, relayed by the coordinator 04:32): code push and `.github/workflows` allowed within Phase 2; live-DB migration, deploy and restart stay forbidden. Pushed branch only, never `mvp/sprint-1`.

Where: branch `p2d-flyway` (https://github.com/youssef235/app-builder-backend/tree/p2d-flyway), PR https://github.com/youssef235/app-builder-backend/pull/1 (title says DO NOT MERGE). 5 files, byte-verified by sha256 against the local commit 942c54f: `pom.xml` (flyway starter + flyway-database-postgresql), `src/main/resources/application.properties` (flyway on, baseline-on-migrate, baseline-version=1; ddl-auto still `update`), `src/test/resources/application.properties` (flyway off for H2), `db/migration/V1__baseline.sql` (sha256 0d4ae907f003a503713a8dfb47d1fde1ec166c0391e8aa14ae20bda4fd2122c1, 53 tables), `.github/workflows/postgres-lane.yml` (sha256 af6e74f3672f7a0e3d68f1b6f256a65cbcdc49678ef76aadcee372ec39a4ad97). A `test.yml` already existed at `.github/workflows`; the Plan above was wrong on that point.
ddl-auto=validate: separate local commit 1813540, NOT pushed (condition d). Reason: validate must not reach the live jar before the Owner returns.
MERGE is forbidden until the Owner returns: merging turns Flyway on in `application.properties` on `mvp/sprint-1`, and the next restart of the laptop jar would stamp the live DB. That is the live-migration step. Running jar stays 373ac9e.

Versions: V1 is built from the Hibernate-generated schema, NOT from pg_dump output [live]. pg_dump/psql in the sandbox are 14.24, used only for scratch dumps [live]. CI Postgres 16.16 (embedded here, `postgres:16` service container in CI) [live]. Flyway 12.4.0 [live]; Redgate lists PostgreSQL 12 to 18 as supported [src: https://documentation.red-gate.com/flyway/getting-started-with-flyway/system-requirements/supported-databases-and-versions]. Neon major 18.7 [live, read-only `SHOW server_version`, Owner OK 04:21]. [unproven] V1 applied on PG 18 (no PG 18 binary here).

Lanes [live]:
- Empty lane PG 16.16: jar boots, Flyway applies "1 baseline", 53 tables, health 200. CI: postgres-lane run 46217335969 SUCCESS (https://github.com/youssef235/app-builder-backend/actions/runs/46217335969), empty Postgres 16 service container, Flyway V1 + ddl validate, health OK.
- Old-schema lane (schema-only dump of the jar a92994e booted on an empty PG 14, 1723 lines): new jar stamps "Flyway Baseline" at v1, ddl update adds the missing tables, 55 tables, health 200. Orphans `coupons` and `coupon_uses` untouched.
- ddl-auto=validate on the pristine a92994e schema fails with "missing column [abi] in table app_builds": that schema predates HEAD. Expected.
- H2 lane: 404 tests, 0 failures, 0 errors locally. CI backend-tests #9 on the PR: SUCCESS, https://github.com/youssef235/app-builder-backend/actions/runs/46217335882 [live 04:52].
- Full suite on PG 16.16 with Flyway + validate: 404 run, 397 pass, 1 failure + 6 errors. 6 errors are tests that pin an H2 URL (SeedDefaultTest 2, SeedOffTest 1, OldSchemaBootTest 3). 1 failure is data isolation (BookingCatalogControllerTest.aVenueWithoutServicesStillOpens: expected 0 services, got 1, Postgres keeps rows across test classes). No test edited. So CI does only the empty-PG16 boot proof; the full suite stays on H2.

Schema diff:
- V1 (PG 16) vs HEAD built by ddl update (PG 14): 359 vs 359 columns, 0 column diffs, 0 check/FK diffs; 20 rows of unique-constraint/index NAME differences only (Hibernate `uk...` vs Postgres `*_key`). Caused by create vs update, not by 14 vs 16.
- V1 vs pristine a92994e: only in old: `coupons`, `coupon_uses`. Only in V1: `app_users`, `coupons_v2`, `coupon_uses_v2`, `store_banners`, `store_cart_coupons`, plus columns `app_builds.abi`, `store_cart_entries.app_id`, `store_categories.app_id`, `store_orders.app_id/coupon_code/coupon_discount`, `store_products.app_id`, `store_reviews.app_id`. All REAL differences (old schema predates later commits), none version-only.
- V1 vs LIVE Neon [live, read-only, 2 SELECTs on information_schema.columns, project app-builder, production]: live has 55 public tables and 371 columns. Without the 2 orphans: 359 columns, md5 of the ordered "table.column:type:length:nullable" list = db1bfd7814358965d243a65d94cc7401, identical to V1 on PG 16.16. So live columns equal V1. [unproven] constraint and index names on live, and V1 on PG 18.
- The snapshot `db-snapshot-20261128-1535` is CSV row data, not a schema; it was not used for the diff (condition c said "restored-snapshot schema"; the live read-only diff replaces it).

HARD LIMITS observed: no live DB change (only the read-only SELECTs above), no deploy, no restart, no AT-/E2E- edit, nothing merged, nothing pushed to `mvp/sprint-1`.

### Evidence P2-D part 2 step 1  (status: DONE-CLAIMED, backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~05:25; pushes to the side branch p2d-flyway only, under the Owner 04:31 general permission as the coordinator relayed at 05:11; markers: [live] I ran it, [src] source)
1. [live] V2 deleted: V2__store_children_app_id.sql and src/test/sql/v2_store_children_app_id.sql removed from p2d-flyway; postgres-lane.yml restored to sha256 af6e74f3672f7a0e3d68f1b6f256a65cbcdc49678ef76aadcee372ec39a4ad97 (no V2 step). Branch unmerged, PR #1 stays open.
2. [live] Allow-list test src/test/java/com/youssef235/appbuilder/tenancy/TenancyAllowListTest.java (sha256 4495f24f618d3899aeaed7e1ceb1c21da44e8dd96e0bc3dc68d94a047145e486, 3 tests). Failing run: with support_messages removed from the list, everyTableWithoutAppIdIsListed failed ("Expecting empty but was: [support_messages]"), and a deliberate unlisted table zz_deliberate_unlisted is caught. Passing run: 3 tests, 0 failures.
3. [live] Full suite on H2 at HEAD plus the new test: 407 tests, 0 failures, 0 errors. No AT-/E2E- edited.
4. [live] FK check for the 4 tables (V1 lines 74-77): order_id references store_orders, product_id references store_products. FINDING: no ON DELETE CASCADE anywhere in V1 (grep count 0) and no @OnDelete in source, so P2-D1 (a) is NOT met for any of the 12 CHILD tables. Not fixed; see Q2 in Section 7.
5. [live grep] The 4 tables and their embeddables appear only in StoreOrderJpaEntity and StoreProductJpaEntity (CollectionTable), the 2 embeddable classes, and StoreOrdersRepositoryImpl lines 45, 52, 91 (mapping during save or read of an order). No @Query or native query names them. Condition (b) holds.
6. [live] Classification (update 21), full table in docs/evidence/TENANCY_CLASSIFICATION.md (jar sha256 5b4a32bb2af403c598b37cd0ed5a777ff51572e64fc2ed36730c02d8d88427bb built from local HEAD without V2; empty PostgreSQL 16.16; Flyway 12.4.0). Counts of the 53 tables the jar creates: PLATFORM 4 (users, user_apps, app_builds, app_keystores), SCOPED 11 (already have app_id), CHILD 12, NEEDS app_id 26, ORPHAN 0 (coupons and coupon_uses are not created by the jar; they exist only in the snapshot and the live DB). Row counts per NEEDS table are from the LOCAL snapshot copy, counts only.
7. [live] The jar booted on empty PG 16.16 with ddl validate: health 200, 53 tables plus the Flyway history table. Neon was not touched in this step. The live jar stays 373ac9e.
8. CI after the push: see the PR #1 checks (reported separately).

### Plan P2-D part 2 (BIG; plan only, NOT started; written 04:55 under the Owner's 04:31 general permission; no live change; design points below are PROPOSALS awaiting a decision)

Facts [src, V1 on branch p2d-flyway]: 13 of 53 tables already carry `app_id` (app_builds, app_keystores, app_users, coupons_v2, coupon_uses_v2, signing_tokens, store_banners, store_cart_coupons, store_cart_entries, store_categories, store_orders, store_products, store_reviews). 40 do not (booking_*, bookings, cart*, catalog_*, favorite_items, loyalty_*, notifications, order*, payment_methods, profiles, saved_addresses, store_order_*, store_product_*, support_messages, user_apps, user_settings, users). No `app_managers`, no blueprint table, no secrets table exist.
1. Each step is its own Flyway migration `V2..Vn` (new files only, V1 untouched), applied by the CI postgres lane on an empty DB; the live DB is NOT touched (live apply waits for the Owner; merge of PR #1 is also his).
2. `app_id` on the 40 tables: add `app_id varchar NOT NULL DEFAULT 'tpl-store'`-style backfill per the existing store pattern (Architect 5b), plus index, repository filters, tests. Proposal: do it in groups (store children, booking, restaurant/catalog, user data), one PR group per migration.
3. `app_managers(app_id, user_id, role)` + a MANAGER route class in security config, with tests (AT-style) for allow and deny.
4. Blueprint storage: table `app_blueprints(app_id, version, manifest_json, created_at)`, write/read API, no live use yet.
5. Per-app encrypted secrets store (merchant keys): AES-GCM at rest, key from an environment variable (zero cost), never returned by any API, write-only; no payment code (standing rule).
6. Tests: existing 404 stay green on H2; new tests added only (no AT-/E2E- edit); postgres lane stays the empty-DB boot proof, extended with the new migrations.
7. Evidence: one Section 6 block per step, DONE-CLAIMED, counts and CI run ids.
8. HARD LIMITS: no live Neon change, no deploy, no restart, no merge of PR #1 or later PRs to `mvp/sprint-1`, no payment/subscription/pricing/legal code.
9. OPEN design questions (escalated to the coordinator): (a) for the 40 tables, which `app_id` default/backfill per table family (restaurant and booking templates have their own template app ids?); (b) is `app_users` the identity source that `app_managers` points to; (c) blueprint JSON schema comes from P2-B's manifest (frontend); (d) secrets key rotation policy.

### Evidence P2-D part 2 step 2: blueprint storage + FK cascade  (status: DONE-CLAIMED, backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~06:10; pushes to the side branch p2d-flyway only, under the Owner 04:31 general permission [relayed]; includes Architect update 24 Q2 and Q3 [relayed]; markers: [live] I ran it)
1. [live] Files on p2d-flyway, all byte-verified by raw sha256: V2__app_blueprints.sql (7c94ab5d...3d0a: app_id, version, schema_version, blueprint_hash, payload, created_at, created_by; app_id NOT NULL no DEFAULT; PK app_id+version), V3__child_fk_on_delete_cascade.sql (e895b911...c8e2), package blueprints (entity, repository, service, BlueprintSchema, controller, exception), BlueprintControllerTest (dfcba8a0...229b), BlueprintSchemaTest (94dac5ab...8471), postgres-lane.yml (2f137efa...069b). V2 was edited in place (never merged or applied anywhere). V1 untouched. Branch unmerged, PR #1 open, Neon not touched.
2. Q3 (schema_version): payload is a JSON object with an integer schema_version (kept also in a column); blueprint_hash = sha256 of the stored payload; created_by = the owner's user id. Reader rejects a higher schema_version with BLUEPRINT_SCHEMA_TOO_NEW (HTTP 422); an older one goes through explicit upcasters one step at a time (BLUEPRINT_NO_UPCASTER if a step is missing). CURRENT is 1 and nothing is older yet, so the upcaster path is proven by a unit test with a test-only schema 3 reader (1 to 2 renames a field, 2 to 3 adds one). schema_version 1 is frozen together with the P2-C shared test vectors (not yet delivered by P2-C).
3. API (deviation from plan, owner route class like the apps module): `PUT|GET /api/v1/apps/{userId}/{appId}/blueprint`, `GET .../blueprint/{version}`. Errors: 400 invalid, 413 over 256 KB, 404 none or other user's app, 422 newer schema.
4. Q2 (cascade): V3 finds each FK of the 12 CHILD tables through pg_constraint (no hardcoded names), drops it and re-adds it with the same name ON DELETE CASCADE, and raises an error if one is missing. The lane has a new "Migration checks" step: 12 FKs with confdeltype 'c', 0 with another action, Flyway history is exactly 1,2,3. [live local] On an empty PG 16.16 the same three checks give 12, 0, "1,2,3". P2-D1 condition (a) is met by V3 plus that test. NOT yet run: the pg_dump rehearsal on a restored snapshot (needs a restored copy; pg_dump here is v14 and the live server is PG 18).
5. [live] Tests: 12 new, all pass (8 controller: write/read/versions, 404 before write, other user denied, app A not visible via app B, invalid and oversize, schema_version/hash/creator stored, missing or bad schema_version rejected, newer schema rejected with the explicit code; 4 schema: current unchanged, newer rejected, two-step upcast, missing upcaster fails). Full suite on H2: 419 tests (407 + 12), 0 failures, 0 errors. No AT-/E2E- edited. The allow-list test is unchanged and passes.
6. [live] Jar sha256 969392f4568c1355011ed39c91395bb01aa9ffc9a55b9ef6be72a4dc460c23c1 (local tree, which also holds the already-deployed uncommitted store edits) booted on an empty PostgreSQL 16.16 with Flyway on and ddl validate: health 200, Flyway history "1,2,3" all success, app_blueprints columns all NOT NULL with no default. Flyway 12.4.0.
7. CI on p2d-flyway: postgres-lane #25 Success on the final push (it runs the new FK check). backend-tests for the final push: see the PR #1 checks; runs in between fail or are cancelled while files are pushed one by one.
8. Known limit: two concurrent writes for the same app can collide on the primary key (one gets a 500). To handle when concurrent writers exist.

### Evidence P2-D part 2 batch 1: app_id on 6 user-data tables  (status: DONE-CLAIMED, backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~06:35; pushes to the side branch p2d-flyway only, under the Owner 04:31 general permission [relayed]; Architect updates 24 and 25 [relayed]; markers: [live] I ran it)
1. [live] Pushed to p2d-flyway, 28 files, all byte-verified by raw sha256 against the local commits: phase 1 (ScopeIds, TenantContext.scopeAppId, JjwtTokenVerifier rejects an app token whose appId starts with "_", UserApp rejects an id starting with "_", ScopeResolutionTest 5 tests), V4__user_data_app_id.sql, ProfileId, SettingsId, entities and repositories of the 6 modules, TenancyAllowListTest, UserDataScopeIsolationTest, postgres-lane.yml (sha 5a53416d...2ce2bd, history now 1,2,3,4 plus an app_id check). Branch unmerged, PR #1 open, Neon not touched, no deploy.
2. P2-D2 (Option C) as applied: scope comes from TenantContext.scopeAppId() in one place (app token = its appId, platform token = "_platform"); no appId from path, body or header. created_by (blueprints) still comes from the path after the ownership check. Ids starting with "_" are reserved: app creation and the token verifier reject them (tests).
3. V4: deletes the old rows of the 6 tables (Owner decision 1, demo data; relayed), adds app_id varchar NOT NULL, no DEFAULT, no trigger, no backfill. profiles PK (app_id, id), user_settings PK (app_id, user_id); favorite_items unique (app_id, user_id, item_id) (old unique found through pg_constraint, not by name); indexes (app_id, user_id) on notifications, payment_methods, support_messages. The 4 platform tables are untouched.
4. Allow-list: the 6 left NEEDS; class PENDING_P2H holds the other 20 tables (due P2-H), with a size baseline of 20 that may only shrink, plus a test that no table with app_id stays PENDING. AT-3 stays satisfied through the "_platform" scope.
5. [live] New tests: UserDataScopeIsolationTest (4: the same user id in "_platform", app A and app B never mixes on all 6 tables and reads see only their own scope; read-all touches only the caller's scope; "_platform" as app token is rejected with 401; app creation rejects reserved ids) plus ScopeResolutionTest (5) and pendingOnlyShrinks (1). Full H2 suite: 429 tests (419 + 10), 0 failures. No AT-/E2E- edited. Note: the support route writes two rows per POST (user message and the reply).
6. [live] Jar sha256 e5578ffc92bce1f1313712c79c5aaeff85513478dcad05b8817cf0b03d3b67e7 (local tree, which also holds the already-deployed uncommitted store edits) booted on an empty PostgreSQL 16.16 with Flyway on and ddl validate: health up, history 1,2,3,4 all success, app_id NOT NULL with no default on all 6.
7. [live] CI on p2d-flyway, final push: postgres-lane #54 Success, backend-tests #62 Success. An earlier lane run (#53) failed because the lane still expected history "1,2,3"; fixed in the workflow, not in a test.
8. Routes covered: PUT and GET /profiles/{id}, PUT /settings/{userId}, POST /notifications/{userId} (+ read-all), POST /favorites/{userId}, POST /payments/{userId}/methods, POST /support/{userId}/messages. Legacy restaurant and booking builds keep writing to "_platform" until P2-H.
9. OPEN: "schema_version 1 frozen with the P2-C test vectors" is NOT frozen; it stays open until the vectors arrive. Proof gap: the pg_dump rehearsal on a restored snapshot is not done (it touches live; waits for the Owner). Applying V4 to live deletes the demo rows of the 6 tables: covered by Owner decision 1, waits for the Owner's return (PR #1 merge step).
10. Questions for the Architect: none.

### Evidence P2-D part 2 step 3 phase M1: app_managers pool + MANAGER token type  (status: DONE-CLAIMED for M1 only; M2 and M3 NOT started; backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~09:40; pushes to p2d-flyway only, under the Owner 04:31 general permission [relayed]; markers: [live] I ran it, [src] source)
1. [live] Pushed to p2d-flyway, 14 files, all byte-verified by raw sha256: V5__app_managers.sql, package managers (AppManager, JPA entity, Spring Data repo, repository port and impl), ManagerIdentityTest, TokenType (MANAGER), TokenIssuer and JjwtTokenIssuer (issueForManager), JjwtTokenVerifier, TenantContext, RouteClassPolicy, postgres-lane.yml. Branch unmerged, PR #1 open, Neon not touched, no deploy.
2. Spec [src]: PLATFORM_VISION Section 5 decision 8 (read, not edited). Table app_managers(id PK, app_id NOT NULL no DEFAULT, email, password_hash, display_name, role, created_at); unique (app_id, email); FK to user_apps ON DELETE CASCADE. role holds only "manager" for now.
3. Token: typ=manager plus appId, appId only from the verified token. The verifier rejects a manager token with a blank or "_" appId (same rule as app tokens). TenantContext.scopeAppId() returns the manager's appId (a manager never falls into "_platform").
4. SAFETY FIX found while building: before M1 any token type that was not APP was treated as allowed on every route. RouteClassPolicy now has an explicit MANAGER branch: allowed only on the MANAGER list (EMPTY in M1) and the OPEN list, denied on PLATFORM_ONLY, APP_ONLY, BOTH and unknown routes. So a manager token is closed everywhere until M3 decides the list.
5. [live] Tests: ManagerIdentityTest 6 new (token type and appId; blank or reserved appId rejected; policy closed on 14 route patterns, open only on health and auth; real 403 on apps, favorites, profiles, settings, notifications; same email in two apps are two accounts and lookup is per app; duplicate email in one app rejected). Full H2 suite: 435 tests (429 + 6), 0 failures. No AT-/E2E- edited.
6. [live] Jar sha256 45fc1beacde4c352332dcad7fc6d008bc0606db19f653ee0aa76488a70befa0c (local tree, also holds the already-deployed uncommitted store edits) booted on an empty PostgreSQL 16.16 with Flyway on and ddl validate: health up, history 1,2,3,4,5 all success, app_managers.app_id NOT NULL with no default, 1 FK with ON DELETE CASCADE.
7. [live] CI on p2d-flyway, final push: postgres-lane #68 Success (history now 1..5 plus a check for the cascade FK), backend-tests #76 Success.
8. Known limits: the FK and its cascade are proven on PG only (H2 entities have no FK). No login, no way to create a manager yet (phase M2). The MANAGER route list is empty (phase M3; /store-admin/** is the proposal and needs a check that every store-admin query filters by appId).
9. OPEN: how the first manager password reaches the customer (handover and reset are not in M2). schema_version 1 freeze with P2-C vectors still open. pg_dump rehearsal still a proof gap (waits for the Owner). V4 and V5 apply to live only after the Owner returns (PR #1 merge step).
10. Questions for the Architect: none.

### Evidence P2-D part 2 step 3 phase M2: create manager and manager login  (status: DONE-CLAIMED for M2 only; M3 NOT started; backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~09:50; pushes to p2d-flyway only, under the Owner 04:31 general permission [relayed]; markers: [live] I ran it)
1. [live] Pushed to p2d-flyway, 6 files, all byte-verified by raw sha256: ManagersService, ManagersController, ManagersException, ManagerAuthTest, RouteClassPolicy (OPEN list gets /api/v1/manager-auth/**), SecurityConfig (same path permitAll). No new migration (V5 from M1 is enough). Branch unmerged, PR #1 open, Neon not touched, no deploy.
2. Routes: `POST /api/v1/apps/{userId}/{appId}/managers` (owner route class: platform token plus OwnershipGuard plus AppsService.get, so another user's app is 404 and another user's path is 403); `POST /api/v1/manager-auth/{appId}/login` (open). A manager token is rejected on the create route (403) and on /apps/** (403).
3. Passwords: BCrypt hash only; the password is never returned, never logged; responses carry id, appId, email, displayName, role. Minimum length 6 (same rule as app users). Email is trimmed and lower-cased; unique per app (409 on a duplicate).
4. Login: an unknown app, an unknown email and a wrong password return the same 401 body. When the account does not exist a dummy BCrypt check runs so the cost is similar. The token carries typ=manager and the appId from the account row, never from the request body.
5. [live] Tests: ManagerAuthTest 6 new (owner creates then manager signs in and the token verifies as MANAGER of that app; same answer for 3 failure kinds; a manager of app A is not a manager of app B and the same email can exist in both with different passwords; another user cannot create for my app; duplicate and short password rejected; a manager token cannot create managers or reach owner routes). Full H2 suite: 441 tests (435 + 6), 0 failures. No AT-/E2E- edited.
6. [live] Jar sha256 3a85fdd63ece7302767514d56bafa3bfaef89dc58c04eb3c31cdc600dd91eb3a (local tree, also holds the already-deployed uncommitted store edits) on an empty PostgreSQL 16.16, Flyway on, ddl validate: health up, history 1,2,3,4,5. Real flow by curl: register owner, create app, create manager 201, login 200, wrong password 401, stored hash starts with $2a$ (BCrypt), then DELETE of the app returned 204 and app_managers went from 1 row to 0 (the FK cascade works on PG).
7. [live] CI on p2d-flyway, final push: postgres-lane #74 Success, backend-tests #82 Success.
8. Known limits: no password reset and no handover of the first password (OPEN question for the Architect, recorded in the plan item 9; the Vision says reset is required before external customers). No rate limit on the login route (same as app-auth today). The MANAGER route list is still empty (phase M3).
9. OPEN: schema_version 1 freeze with P2-C vectors; pg_dump rehearsal proof gap; V4 and V5 apply to live only after the Owner returns (PR #1 merge step).
10. Questions for the Architect: none.

### Evidence P2-D part 2 step 3 phase M3: manager route list for /store-admin/**  (status: DONE-CLAIMED for M3; backend lane, BIG; the Architect verifies; recorded 2026-11-29 ~14:46; pushed to p2d-flyway only, under the Owner 04:31 general permission [relayed]; VERIFICATION IS LOCAL, NOT CI; markers: [live] I ran it, [src] source)
1. [src] Decision: Architect update relayed 14:32: requireAccess for /store-admin/** (platform token = owns(); manager token = token appId equals path appId); the MANAGER list is /store-admin/** only. Condition "first verify every store-admin query filters by appId": checked in source, every call in StoreAdminPortAdapter passes appId to repositories that filter by app_id (categories, products, product, orders page and count, order find, status update, category and product writes). No query without appId was found, so no STOP.
2. [live] Pushed to p2d-flyway, 8 files (commit 15626d9 local): RouteClassPolicy (MANAGER list = /api/v1/store-admin/**), AppsAppOwnerAdapter (a manager token passes only when its appId equals the path appId; other tokens use the unchanged ownership lookup), StoreAdminService (requireOwner renamed requireAccess, no logic change), ManagerIdentityTest (the interim "manager closed on store-admin" case is replaced by an allowed case; this is the M1 interim rule, not an AT-/E2E- test), new ManagerStoreAdminTest. Branch unmerged, PR #1 open, Neon not touched, no deploy.
3. [live] ManagerStoreAdminTest, 5 new: allow own app (list, create, delete) and the owner sees the same rows; deny app B for a manager of app A on every admin route; deny /apps/** (3 routes) and every other route class (store, cart, orders, coupons, services, favorites, payments, support, profiles, settings, notifications); isolation between two apps and two owners, unknown app denied; app token and no token stay out. Fails before the change: 2 of 5 fail on the old policy (the 3 deny tests pass on both, since default is closed).
4. [live] Full H2 suite: 465 tests, 0 failures (459 + 5 + 1 from the blueprint fix below). No AT-/E2E- edited.
5. Known limits: no rate limit on manager login; a manager token stays valid until it expires even if the manager row is later deleted (no revocation check): OPEN, not covered by this phase. [unproven] on PostgreSQL and CI: no migration changed, but the lane was not re-run (CI outage, see SV1/SV2 blocks).
6. Questions for the Architect: none.

### Evidence P2-D part 2 step 2 fix: concurrent blueprint write answers 409  (status: DONE-CLAIMED, SMALL; backend lane; recorded 2026-11-29 ~14:46; same push as M3)
1. [src] Decision: Architect update relayed 14:32, item 1e: a concurrent blueprint write must return 409, not 500, with a fails-before/passes-after test.
2. [live] Change: BlueprintService.write uses saveAndFlush and maps a key violation (two writers took the same next version) to BlueprintException BLUEPRINT_CONFLICT; BlueprintController maps it to 409 with code BLUEPRINT_CONFLICT. No schema change.
3. [live] Test BlueprintConflictTest (1 new, deterministic: the repository is made to raise the key violation): before the change the test errors (the violation reaches the client as a 500); after the change it passes and a retry stores version 2. The 8 existing blueprint tests stay green. Full H2 suite 465, 0 failures.
4. [unproven] a real two-thread race on PostgreSQL was not run; the mapping covers the key violation and the optimistic-lock exception. CI not run (outage).

### Evidence P2-I1 phase SV1 (services backend module; DONE-CLAIMED, PRELIMINARY, awaiting the Architect; pushed 10:25 to p2d-flyway under the Owner 04:31 general permission [relayed])
- [src] Commit e9fd40a (local), 11 files by name, raw sha of all 11 verified on GitHub: V7__services.sql (services, service_requests, app_id NOT NULL no DEFAULT, FK cascade, 3 cascade FKs); package `services` (owner CRUD + request inbox under /apps/**, end-user routes under /api/v1/services/** with the app from the token only); RouteClassPolicy: `/api/v1/services/**` added to APP_ONLY (platform and manager tokens refused); lane history 1..7 plus FK and NOT NULL checks.
- [live] H2 full suite: 456 tests, 0 failures (451 + 5 new: isolation A/B, active filter, owner-only, token classes, request binding, validation). No AT-/E2E- test touched.
- [live] PG 16.16 boot with Flyway + ddl-auto=validate: history 1..7; owner created a service, an app user listed it and sent a request (201), the platform token got 403 on the user route, deleting the app left 0 rows in services and service_requests. The new lane checks were also run by hand with psql on that DB: 7-version history, 3 cascade FKs, 2 NOT NULL/no DEFAULT columns, all as expected.
- [live] PROBLEM: CI could NOT run for this push. Runs postgres-lane #98 and backend-tests #106 failed in 2s with the GitHub annotation "The job was not started because recent account payments have failed or your spending limit needs to be increased" (Actions billing/quota on the account; the last green runs were #87 and #95 at ~10:09). I did not and will not add any card or payment (zero cost is a hard constraint). The local runs above replace CI evidence until the quota resets or the Owner decides; the Architect should treat SV1 as locally proven, not CI-proven.
- Behaviour: price is display data only (no payment code); manager access NOT opened (waits on M3); category_id is a plain nullable text (no categories table).
- [unproven] CI on SV1; the formal P2-I -> P2-E dependency and the catalog item model question stay open (non-blocking, see plan). V7 applies to live only after the Owner returns (PR #1 merge step).

### Evidence P2-I1 phase SV2 (service categories; DONE-CLAIMED, PRELIMINARY, awaiting the Architect; pushed 10:41 to p2d-flyway under the Owner 04:31 general permission [relayed]; VERIFICATION IS LOCAL, NOT CI)
- [src] Commit cb3cff9 (local), 8 files by name, raw sha of all 8 verified on GitHub: V8__service_categories.sql (service_categories with app_id NOT NULL no DEFAULT and FK cascade; services.category_id FK ON DELETE SET NULL; one UPDATE that nulls pre-existing category ids, safe because V7 is not applied to live); ServiceCategoryJpaEntity, repository, service and controller changes; owner CRUD under /apps/**/service-categories, end-user `GET /api/v1/services/categories` and `GET /api/v1/services?categoryId=`; lane history 1..8 plus 3 new checks.
- [live] H2 full suite: 459 tests, 0 failures (456 + 3 new: filter and delete-keeps-service, cross-app category refused, owner-only and validation). One first run failed (H2 builds its schema from entities, so the FK SET NULL did not exist there); fixed by clearing the category in the service layer on delete, so H2 and PG behave the same. No AT-/E2E- test touched.
- [live] PG 16.16 boot with Flyway + ddl-auto=validate: history 1..8; filter returned 1; a category id of another app or unknown gave 400; deleting the category left the service with NULL; deleting the app left 0 rows in service_categories and services. The 3 new lane checks were run by hand with psql: 1 cascade FK, 1 SET NULL FK, 1 NOT NULL/no DEFAULT column, all as expected.
- [unproven] CI: not run (GitHub Actions refuses to start jobs: account billing or quota, runs #98 and #106 on SV1). When CI returns, the lane is re-run on the latest push. V8 applies to live only after the Owner returns.

### Plan P2-I1 phase SV2: service categories (BIG; PRELIMINARY; plan recorded 10:33 under the Owner 04:31 general permission [relayed] and the coordinator's 10:30 instruction; NOT started until pushed; no live change)
From design brief 5.2 (categories on/off). From SV1 on, verification is LOCAL (H2 + PG 16 boot + psql lane checks), not CI, because GitHub Actions refuses to start jobs (account billing/quota, runs #98 and #106). When CI returns, the lane is re-run on the latest push and the result reported. No card, no payment.
1. V8__service_categories.sql: `service_categories(id PK, app_id NOT NULL no DEFAULT, name varchar(80) NOT NULL, sort int NOT NULL, created_at)`, FK app_id to user_apps ON DELETE CASCADE, index (app_id, sort). Then `services.category_id` gets an FK to service_categories(id) ON DELETE SET NULL (deleting a category keeps its services, uncategorized).
2. Data note: the migration first sets services.category_id to NULL for any value not in the new table. SV1 (V7) is not applied to live and no category value could be valid yet, so no real data is touched.
3. Cross-app rule (the FK alone cannot enforce it): a service may point only to a category of the SAME app; checked in the service layer on create and update (400 INVALID_INPUT), and tested.
4. Owner routes (platform token, ownership checked): `POST|GET /api/v1/apps/{userId}/{appId}/service-categories`, `PUT|DELETE .../service-categories/{id}`. Name 1..80, sort default 0. Manager access stays closed (M3).
5. End-user routes (APP token; app from the token only): `GET /api/v1/services/categories` (sorted); `GET /api/v1/services?categoryId=` filters the active list; an unknown or other-app category id returns an empty list, not an error.
6. ServiceView gets no new field (categoryId already there). No change to request routes.
7. Tests (new only): category CRUD owner-only (other user 404/403, app and manager tokens 403); app B cannot see app A categories; service cannot take another app's category; deleting a category leaves the service with categoryId null; filter works; cascade on app delete (lane check). 456 existing stay green; no AT-/E2E- edit.
8. Delivery: push to p2d-flyway only; lane history 1..8 plus the cascade, SET NULL and NOT NULL/no DEFAULT checks; one Section 6 block marked "local verification"; handoff update.
9. HARD LIMITS: no Neon change, no deploy or restart, no merge, PR #1 stays open, no payment code, no store/restaurant/booking edits, no uncommitted store edits.

### Plan P2-I1 phase SV1: `services` backend module (BIG; PRELIMINARY; plan recorded 10:20 under the Owner 04:31 general permission [relayed] and the coordinator's 10:11 instruction to take the next unblocked item; NOT started until pushed; no live change)
SKIPPED in the order, with reasons (recorded as the coordinator asked): P2-C resolver (frontend agent's lane); P2-E Composer v2 (depends on P2-C, frontend); P2-F generic admin (its manager routes wait on the M3 decision from the Architect); P2-J CI matrix (depends on P2-C). Part 2 of P2-D is otherwise closed except M3 (batch 2 of app_id stays deferred to P2-H by update 24).
1. Scope: backend module only, from design brief 5.2: `services` and `service_requests`. NO manifest, no Flutter, no admin block (frontend lane), no payment code (price is display data only: price_minor and price_mode fixed|from|ask).
2. Formal gap [recorded, non-blocking]: P2-I depends on P2-E. The backend module does not need it (the tables and routes stand alone). If the Architect wants it held until P2-E, say so and I stop after the plan.
3. Open question (a) [non-blocking]: services and catalog on one neutral item model? Not decided by P2-A. Default taken: separate tables, as the brief lists them. Nothing here blocks merging them later by migration.
4. V7__services.sql: `services(id PK, app_id NOT NULL no DEFAULT, name, description, duration_min, price_minor, price_mode, active, sort, category_id nullable plain text (no categories table now), created_at, updated_at)`, `service_requests(id PK, app_id NOT NULL no DEFAULT, service_id, user_id, note, status new|seen|done|cancelled, created_at)`. FKs: app_id to user_apps ON DELETE CASCADE on both; service_id to services ON DELETE CASCADE. New tables, no backfill, no trigger.
5. Owner routes (platform token, ownership checked, under /api/v1/apps/{userId}/{appId}/): CRUD `services`; list and update status of `service-requests`. Manager access is NOT opened (waits on M3).
6. End-user routes (APP route class, appId comes from the token only, never from the path or body): `GET /api/v1/services` (active only, sorted), `GET /api/v1/services/{id}`, `POST /api/v1/services/{id}/requests` (user_id = token subject, 404 if the service is not in the token's app or inactive), `GET /api/v1/services/requests/mine`.
7. Limits: name 1..120, description <= 2000, note <= 1000, duration 1..1440 or null, price_minor >= 0 or null (null only with mode ask), page size cap 100 (same Page shape as store-admin).
8. Tests (new only): app A cannot see or request app B services; inactive hidden; owner-only CRUD (other user 404, other path 403, app token and manager token 403 on owner routes); an app token cannot write services; request is bound to the token user and app; validation limits; cascade on app delete (lane check). 451 existing stay green; no AT-/E2E- edit.
9. Delivery: push to p2d-flyway only; lane history becomes 1..7 with the cascade and NOT NULL/no DEFAULT checks; one Section 6 block, DONE-CLAIMED, PRELIMINARY; handoff update.
10. HARD LIMITS: no Neon change, no deploy or restart, no merge, PR #1 stays open, no payment code, no touching the store/restaurant/booking modules or the uncommitted store edits.

### Plan P2-D part 2 step 4: per-app encrypted secrets store (BIG; PRELIMINARY, awaiting the Architect; plan recorded 09:55 under the Owner 04:31 general permission [relayed]; NOT started until pushed; no live change; picked up while M3 waits for the Architect's store-admin decision [relayed by the coordinator 09:51])
1. Spec [src]: Section 0c item 5: per-app, AES-GCM at rest, key from an environment variable (zero cost), never returned by any API, write-only. Purpose: later merchant keys (payments brief). NO payment code, no provider adapter, no keys of any real merchant (standing rule).
2. Key: a NEW env setting APP_SECRETS_MASTER_KEY (base64, 32 bytes), separate from the signing key (signing stays OFF and untouched). Unset means the store is disabled: every call returns a clear SECRETS_DISABLED error, the app still boots. The key is never in the repo, a log or a message; tests use a random in-test key.
3. Phase S1 (one cycle): V6__app_secrets.sql: `app_secrets(app_id varchar NOT NULL, name varchar(64) NOT NULL, ciphertext bytea NOT NULL, key_version int NOT NULL, created_at, updated_at, PK(app_id, name), FK app_id to user_apps(id) ON DELETE CASCADE)`; no DEFAULT on app_id; new table, no backfill.
4. Cipher: AES-256-GCM, random 12 byte nonce, and the app id plus the name are bound as AAD, so a ciphertext copied to another app or name fails to open. key_version column = 1 now (it is what a later rotation will use; rotation policy is the Architect's open question d, NOT built).
5. Phase S1 API, owner route class only (platform token plus OwnershipGuard plus AppsService.get): `PUT /api/v1/apps/{userId}/{appId}/secrets/{name}` (body: value; 204, value never echoed), `GET .../secrets` (names and updatedAt only, never values), `DELETE .../secrets/{name}`. Name rule: lowercase letters, digits, underscore, 1 to 64. Value size cap 4 KB. No route returns a value; the manager token stays closed (default closed).
6. Server-side read: one internal method `reveal(appId, name)` on the service for future adapters (P2-I2). It has NO controller and NO route; a test asserts that no mapped route can return a stored value (response bodies of every secrets route are checked for the plaintext).
7. Logging: values never reach a log line, exception message or toString (tests: a failed decrypt and an oversize value produce messages without the value).
8. Tests, new only: round trip through the service; two apps same name stay separate; AAD binding (ciphertext moved to another app or name fails); wrong key fails; disabled when no key; owner-only (another user 404, another path 403, manager and app tokens 403); list shows names only; delete removes; cascade on app delete is proven on PG in the lane (the lane gets one more check). 441 existing tests stay green; no AT-/E2E- edit.
9. Delivery: push to p2d-flyway only; lane history becomes 1..6 in the same push as V6; one Section 6 block, DONE-CLAIMED, marked PRELIMINARY; handoff update.
10. HARD LIMITS: no Neon change, no deploy or restart, no merge, PR #1 stays open, no payment code, no real secret anywhere, no touching APP_KEYSTORE_MASTER_KEY or the signing switch.

### Evidence step 4 phase S1 (per-app secrets store; DONE-CLAIMED, PRELIMINARY, awaiting the Architect; pushed 10:05 to p2d-flyway under the Owner 04:31 general permission [relayed])
- [src] Commit 99dc20b (local), 13 files by name, raw sha of all 13 verified on GitHub: V6__app_secrets.sql; package `secrets` (SecretsCipher AES-256-GCM with app id + name as AAD, SecretsService, SecretsController, entity, repo); application.properties `app.secrets.master-key=${APP_SECRETS_MASTER_KEY:}`; lane history 1..6 plus FK cascade and NOT NULL/no DEFAULT checks on app_secrets.
- [live] H2 full suite: 451 tests, 0 failures (441 old + 10 new: cipher 4, API 5, disabled 1). No AT-/E2E- test touched.
- [live] PG 16.16 boot with Flyway + ddl-auto=validate: history 1..6; PUT 204; GET list returns names and updatedAt only; DELETE of the app left 0 rows in app_secrets (cascade); the plaintext marker is absent from the boot log. Key was a random throwaway.
- [live] CI on p2d-flyway: postgres-lane #87 Success, backend-tests #95 Success.
- Behaviour: no key set = SECRETS_DISABLED (503), app boots. Owner route class only: other user 404/403, manager token 403, app token 403 (tested). No route returns a value (tested); `reveal` has no controller.
- [unproven] ciphertext-at-rest was checked by the cipher unit test, not by reading the PG row (the psql check returned only the last statement); key rotation policy not built (Architect question d); V6 applies to live only after the Owner returns (PR #1 merge step). Nothing touched Neon, the live jar (373ac9e), or the signing key.

### Plan P2-D part 2 step 3: app_managers + MANAGER route class (BIG; plan recorded 09:30 under the Owner 04:31 general permission [relayed]; NOT started until pushed; no live change; spec source: PLATFORM_VISION Section 5 decision 8, line 116, read not edited)
1. Spec [src]: a third identity pool `app_managers`, scoped by app_id, column `role` (one value `manager` now). Token claim typ=manager plus appId; appId only from the verified token. Owner tokens keep owner-of-app access. Route-class allow-list (D16) gets a MANAGER class.
2. Phase M1 (one cycle): V5__app_managers.sql: `app_managers(id varchar PK, app_id varchar NOT NULL, email varchar NOT NULL, password_hash varchar NOT NULL, display_name, role varchar NOT NULL, created_at)`, unique (app_id, email), no DEFAULT on app_id, FK to user_apps(id) ON DELETE CASCADE (the app_blueprints rule). Entity, repository, domain record; new table so no backfill; allow-list: has app_id, so no entry.
3. Phase M1 also: TokenType gets MANAGER (claim "manager"). Verifier rejects a manager token with no appId or a reserved one (same rule as APP). TenantContext.scopeAppId() returns the manager's appId. Issuer gets issueForManager.
4. Phase M2 (one cycle): login `POST /api/v1/manager-auth/{appId}/login` (open route, like app-auth; the appId in the path picks the pool, then the token carries it; wrong app or wrong password gives the same 401). Account creation: `POST /api/v1/apps/{userId}/{appId}/managers` for the app owner only (platform token + OwnershipGuard); password comes in the request body and is stored as a BCrypt hash; nothing is logged or echoed.
5. Phase M3 (one cycle): RouteClassPolicy gets a MANAGER list. A manager token is allowed ONLY on the MANAGER list and the OPEN list; it is rejected on PLATFORM_ONLY, APP_ONLY and BOTH routes (default closed, like D16). Tests: allow on a MANAGER route for its own app, deny on /apps/**, on store-cart, on the 6 user-data routes, and a manager of app A cannot touch app B rows. AT-style, new files only.
6. Which routes go on the MANAGER list is NOT decided: proposal is `/api/v1/store-admin/**` (today PLATFORM_ONLY) opened to manager tokens, with every store-admin query already filtered by the token appId. This needs a check of the store-admin code in M3 before any change; if it does not filter by appId yet, M3 stops and escalates instead of deciding.
7. AT-/E2E- tests unchanged. The existing suite (429) must stay green on H2; postgres lane boots with validate and checks history 1..5.
8. Delivery: push to p2d-flyway only, update the lane history check to 1..5 in the same phase as V5, record one Section 6 block per phase, handoff update after each.
9. OPEN (not blocking, recorded for the Architect): how the first manager password reaches the customer (the Vision says accounts are created when the app is created and handed over, and a password reset is required before external customers). M2 does not build handover or reset.
10. HARD LIMITS: no Neon change, no deploy or restart, no merge to mvp/sprint-1 or main, PR #1 stays open, no payment, subscription, pricing or legal code, no secrets in repo or messages.

### Plan P2-D part 2 step 2: blueprint storage (BIG; plan recorded 05:32 under the Owner 04:31 general permission, coordinator go-ahead 05:29; NOT started until this plan is pushed; no live change)
1. New table `app_blueprints(app_id varchar NOT NULL, version int NOT NULL, manifest_json text NOT NULL, created_at timestamp NOT NULL, PK(app_id, version))`. app_id has no DEFAULT (Owner decision 1, relayed). A new table, so no backfill and no old rows.
2. Delivered as new Flyway file `V2__app_blueprints.sql` on branch p2d-flyway only (V1 untouched). Applied by the CI postgres lane on an empty DB. NOT merged, NOT applied to Neon.
3. JPA entity + repository + service in a new package `blueprints` (same layering as the other modules). Hibernate validate must match V2 on the empty PG.
4. API proposal: `PUT /api/v1/apps/{appId}/blueprint` writes the next version; `GET /api/v1/apps/{appId}/blueprint` reads the latest; `GET .../blueprint/{version}` reads one. Only the app owner (user_apps ownership check already used by the apps module) may write or read. No live use yet.
5. manifest_json is stored as opaque text with a size cap (proposal 256 KB) and a JSON-syntax check only. The schema belongs to P2-B (frontend); the backend does not interpret it. OPEN (not blocking): does the Architect want a schema_version field?
6. Tests, new only: write then read, version increments, another user's app is denied, oversize and invalid JSON rejected, app A cannot read app B. Existing 407 stay green on H2; no AT-/E2E- edit. The allow-list test gets no new entry (the table has app_id).
7. Evidence block "Evidence P2-D part 2 step 2" (DONE-CLAIMED, max 15 lines): test counts, CI run ids, jar sha, PG 16.16, no live contact.
8. HARD LIMITS: no Neon change, no deploy or restart, no merge to mvp/sprint-1 or main, no payment/subscription/pricing/legal code, no secrets.
9. Order after this step: app_managers + MANAGER route class, then the secrets store (env key, marked "preliminary, awaiting the Architect").

### Plan P2-D part 2 batch 1: user-data tables get app_id (BIG; plan recorded ~06:10 under the Owner 04:31 general permission; DONE-CLAIMED, see Evidence below; no live change)
1. Tables: profiles, user_settings, notifications, favorite_items, payment_methods, support_messages. Decisions: Q1 (update 24) and P2-D2 (update 25).
2. TenantContext gets one method that returns the scope: appId for an app token, "_platform" for a platform token. Every repository call of the 6 modules takes the scope from there; no appId from path, body or header.
3. Reserved ids: UserApp.create (apps use random UUIDs today) rejects an id starting with "_" (a guard plus test); JwtAuthenticationFilter rejects an app token whose appId starts with "_" (test).
4. New Flyway file V4: for each of the 6 tables delete the old rows (Owner decision 1: all demo, no backfill; the platform tables users, user_apps, builds, keystores are NOT touched), then add `app_id varchar NOT NULL` with no DEFAULT and no trigger. profiles and user_settings: primary key becomes (app_id, user_id). The other four: an index and unique constraints that include app_id.
5. Entities, repositories and services of the 6 modules filter and write by (scope, user id). Controllers keep their paths and OwnershipGuard (route contract unchanged).
6. Allow-list test: the 6 leave the NEEDS list. New class PENDING (due P2-H) holds the remaining NEEDS tables and may only shrink: a size baseline assertion. Batch 2 tables stay PENDING.
7. Tests, new only: reciprocal isolation (platform token cannot see or write an app's rows; app token cannot see "_platform"; app A cannot see app B), reserved-id rejection (app creation and token verifier), composite key (same user id in two scopes), all 6 routes on both token types. The 419 existing tests must stay green on H2; the postgres lane boots on the V4 schema with validate. No AT-/E2E- edit; AT-3 (legacy token without typ gets 200 on /profiles/{id}) is kept by the "_platform" scope.
8. Applying V4 to the live Neon DB would delete the demo rows of these 6 tables: it waits for the Owner (the PR #1 merge step), as do all migrations.
9. Evidence: one Section 6 block, DONE-CLAIMED, counts, CI run ids, jar sha, PG 16.16.
10. HARD LIMITS: no Neon change, no deploy or restart, no merge to mvp/sprint-1 or main, no payment, subscription, pricing or legal code, no secrets.

## 7. Questions for the Architect (agents write here)

- Architect decisions relayed by the Owner 2026-11-29 14:32, recorded as relayed (answers to the 4 open questions): M3 approved (see Evidence M3); secrets key rotation deferred to the P2-L backlog; SV1 and SV2 accepted as backend-only PRELIMINARY, no SV3; services and catalog stay separate tables. Also: re-run the lane on the latest p2d-flyway push when CI returns and report run ids; before any merge or live Flyway a pg_dump rehearsal including V3 and V4 plus the Owner's explicit go. Open for the Owner: PLATFORM_VISION Section 15 items 7, 8 and 9; GitHub Actions billing with no card (the frontend repo CI also fails jobs in 2s without steps, same pattern).
- None from agents yet. Recorded from the Architect SYNC update 15 (relayed 04:01):
  - ANSWERED: AI cost (a FREE AI, zero cost kept); store credentials model (guidance only, no keys held: OS-PUBLISH-KIT); iOS build (on the customer's device, no macOS runner: OS-IOS); pricing (decided later, the platform is free now); collection (manual first, plus online on the platform's own account when OS-PLAN opens).
  - OPEN: choice of the free AI provider (before OS-DESIGN-AI); PLATFORM_VISION Section 15 items 7, 8 and 9.
  - Note: Section 15 items 3 and 5 of PLATFORM_VISION are now answered or deferred as listed above. PLATFORM_VISION.md was NOT edited.

- Architect SYNC update 22 (relayed by the coordinator 05:02, Owner decision recorded 2026-11-29), recorded as relayed:
  - OWNER DECISION 1: there is no real or important customer data on the platform. All store, restaurant, booking and app-user rows are demo/test data, including the Owner's app 6de21f7b. No exceptions.
  - Effect on P2-D part 2 (app_id): for tables classified "needs app_id", old rows may be deleted or reseeded under tpl-*; NO backfill logic is to be written. Platform tables (users, user_apps, builds, keystores) are NOT covered by this decision: no touching without a pg_dump and the Owner's explicit OK. Orphans (coupons, coupon_uses): untouched until cleanup is decided. Column form: `app_id NOT NULL` with NO DEFAULT. This answers open design question 9(a) of "Plan P2-D part 2" (no backfill). The read-only classification task from update 21 stands.
  - RESOLVED 05:06 by Architect update 23 (relayed): see decision P2-D1 and "Evidence P2-D part 2 step 1". The V2 draft was deleted from the branch p2d-flyway at ~05:22 (parent message 05:11, covered by the Owner 04:31 permission for the side branch).

- Architect SYNC update 23 (relayed 05:06), recorded as relayed: P2-D part 2 step 1 = Option A. No app_id on the 4 element-collection tables (store_order_lines, store_order_steps, store_product_colors, store_product_sizes), class CHILD; the parent row enforces isolation; a BEFORE INSERT trigger is a hidden DEFAULT and is rejected.
  - DECISION P2-D1 (PLATFORM_VISION not edited): a CHILD table may have no app_id only if (a) an FK with ON DELETE CASCADE to a parent that has app_id, (b) it is loaded only through the parent, (c) it is on the allow-list. If any code path must read a CHILD table on its own, convert it to an entity with app_id first.
- QUESTIONS WAITING FOR THE ARCHITECT: none from the backend agent at 06:10. Answered:
  - Architect update 24 (relayed 05:52, from the Owner), recorded as relayed. Q1 DECISION: all user-data tables get app_id. Batch 1 now: profiles, user_settings, notifications, favorite_items, payment_methods, support_messages. Batch 2 deferred to P2-H: saved_addresses, loyalty_*, booking_*, other restaurant/booking tables; the allow-list gets a class PENDING (due P2-H) that may only shrink; the Owner may veto. Rules: app_id from the token only (D3); unique constraints include app_id; NOT NULL, no DEFAULT, no trigger, no backfill (old rows dropped or reseeded). Phase 1 T-BE5 "user-scoped only" is retired. Before batch 1: list every route that inserts with a platform token (done, below).
  - Q2 DECISION: Flyway migration, not @OnDelete: V3 (see Evidence step 2). Q3 DECISION: add schema_version (see Evidence step 2).
  - Route inventory (backend agent, 05:53, [src] HEAD): routes that write to the 6 batch-1 tables, all BOTH in RouteClassPolicy, path has userId and no appId: PUT /profiles/{id} and GET /profiles/{id} (inserts a seeded row when absent); PUT /settings/{userId}; POST /notifications/{userId}; POST /favorites/{userId}; POST /payments/{userId}/methods; POST /support/{userId}/messages. No other module calls these services; no seeder writes these tables. Frontend report (relayed 05:54): generated apps use app tokens; the restaurant and booking previews and the platform's own settings and notification screens use platform tokens on these routes.
  - DECISION P2-D2 (Architect update 25, relayed 05:54, from the Owner): Option C. Scope is resolved from the token in one place (TenantContext): app token gives its appId; platform token gives the reserved scope "_platform" (precedent "_shared" in BE-4). Explicit in code and tested; DB stays NOT NULL with no DEFAULT, no trigger, no backfill. Ids starting with "_" are reserved: app creation rejects them and the token verifier rejects an app token whose appId starts with "_"; tests for both. Reciprocal isolation tests: a platform token cannot read or write any app's rows; an app token cannot touch "_platform". Composite keys (app_id, user_id) on profiles and user_settings approved; unique constraints on the other batch-1 tables include app_id. Legacy restaurant and booking builds keep writing to "_platform" until P2-H and go on the allow-list as PENDING (due P2-H). Why not B (403): breaks AT-3, the platform's own screens and legacy builds (D14). Why not A (appId from path): changes the route contract and the meaning of userId.

## 8. Review log (Architect writes here)

| Date | Task | Verdict | Notes |
|------|------|---------|-------|
| 2026-11-29 | P2-A | DONE-CLAIMED by the backend agent | Report in Section 6. Awaiting Architect verification. |
| 2026-11-29 | P2-A | VERIFIED (both halves, backend and frontend; relayed 03:15) | Architect verdict as relayed by the coordinator. |
| 2026-11-29 | Protocol amendments (updates 12+13, relayed 03:40) | recorded | Section 0 (A to E), Section 5 design briefs (calendar, services, content), P2-D part 1 plan in Section 6 awaiting Architect review. Coordinator does not mark any BIG task VERIFIED. |
| 2026-11-29 | D-calendar, D-services, D-content (design briefs) | VERIFIED (pre-approved) by coordinator (per Section 0 (B), relayed 03:45) | SMALL, doc-only; Section 6 block present; no frontend code so analyze/check_rules not applicable; no out-of-scope edits; no AT-/E2E- edits; no live write; no secrets. |
| 2026-11-29 | Owner scope additions (update 15, relayed 04:01) | recorded | Section 0b: 12 rows OS-*, all NOT OPENED, BIG. Questions answered/open in Section 7. Nothing opened. |
| 2026-11-29 | Execution order v1 (update 16, relayed 04:01) | Owner ranking recorded; Architect adjustments (a)(b)(c) recorded as accepted unless vetoed | Section 0c. Nothing opened. |
| 2026-11-29 | D-payments (design brief 5.4) | VERIFIED (pre-approved) by coordinator (per Section 0 (B), relayed 04:03) | SMALL, doc-only; Section 6 block present; no frontend code so analyze/check_rules not applicable; no out-of-scope edits; no AT-/E2E- edits; no live write; no secrets. |
| 2026-11-29 | P2-B | DONE-CLAIMED (relayed 03:42) | PR #20, merge d653e3d, PR CI run 46212133191 success. Block in Section 6. Awaiting Architect verification. |
| 2026-11-29 | P2-B (PR #20 + PR #21, one package, no reopen) | VERIFIED (Architect SYNC update 19, relayed 04:16) | Conditions carried forward (recorded, not blockers): (1) `docs/feature-dod-baseline.json` exempt list (30 features) may only SHRINK; any addition = REJECTED; owners: P2-F (admin, store_*) and P2-H (restaurant, booking). (2) `admin` is declared in 2 of 30 features; P2-F does not close until every feature has an admin block or a written not_declared reason. (3) Permissions, icons and ar admin labels are provisional and are reviewed in P2-F. (4) surfaces/backend/data/integrations/quality are not_declared today; P2-C will define which of them the Resolver requires (provides/consumes/requires at minimum). Frontend lane: P2-C is NOT opened (its spec comes after the P2-D review so both lanes share test vectors); until then only SMALL items from AGENT_TASKS Section 9 P1, read-only investigations first, or idle. |
| 2026-11-29 | Phase 1 carry-over | closed (Architect SYNC update 11, relayed 03:28) | R2-SETTINGS-PUT VERIFIED; row in AGENT_TASKS Section 8. |

## 9. Backlog

- P2-L (Architect decision relayed 2026-11-29 14:32): secrets key rotation is deferred. Needs a key ring and key_version use. Not built now; the S1 store only reserves key_version.
- P2-I (same decision): services and catalog stay separate tables; revisit after P2-C defines catalog-items.

- Frontend half of the P2-A audit (see Section 6, item K).
- Carried from AGENT_TASKS Section 9 (Architect SYNC update 11): verify that the profile tab inside a template preview does not show the Owner's own data and fix it if it does; investigate (read-only first) why a fresh browser with no cookies shows "انتهت الجلسة" before any login. Arabic settings localization stays on the frozen branch fix/settings-ar.

## P2-B addendum (Architect update 16 (a), 2026-11-29): UI strings are keys
- Manifest schema: new required `strings` block (`catalog` key to `{en, ar}`, keys prefixed with the feature id, `coverage` admin_only or full). The `admin` block refers to strings by `{"key": ...}`; inline labels are rejected.
- Definition of Done in code: `tools/manifests.py` fails for a feature outside `docs/feature-dod-baseline.json` that lacks a declared `admin` block or `strings` with coverage full. The 30 existing features are grandfathered (none has full coverage today); the list can only shrink.
- store_catalog and store_orders now declare admin strings (coverage admin_only). 7 more negative scenarios in `tools/test_manifests.sh` (17 in total).
