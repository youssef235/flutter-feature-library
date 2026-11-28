# PLATFORM_VISION.md — Binaa Phase 2: the Feature-First platform

Created: 2026-11-28 by Architect (via Owner). Location in repo: `docs/PLATFORM_VISION.md`, same file and same sha256 in both repos (frontend/library and backend), like `docs/AGENT_TASKS.md`.

- **Owner:** Youssef. **Architect and reviewer:** Claude (specs and verification only, never edits code). **Executors:** the AI agents (one coordinator distributes to the backend and frontend lanes; only the coordinator pushes).
- **Language:** English. **Protocol:** identical to `docs/AGENT_TASKS.md` Section 1 (statuses, evidence blocks, no self-VERIFIED, no weakening of acceptance tests, one commit per task, no secrets). Phase 2 tasks use the IDs in Section 12 and are tracked in `docs/PHASE2_TASKS.md` (created by the coordinator when Phase 2 opens, same format as AGENT_TASKS.md).

## 0. Status and gate (binding)

1. **This file is read-only reference until Phase 1 is closed.** Phase 1 = every task in `docs/AGENT_TASKS.md` (including R1, E2E and R2) is `VERIFIED`, or explicitly cut by the Architect, and the Architect has written `PHASE 1 CLOSED` in AGENT_TASKS.md Section 8.
2. Until then: do not start any Phase 2 task, do not refactor toward this vision, do not rename or restructure existing modules "in preparation". Phase 1 work follows AGENT_TASKS.md only. If you find something in Phase 1 that conflicts with this vision, write it in AGENT_TASKS.md Section 7 and continue.
3. Having about 30 features does NOT mean the platform is architecturally complete. Phase 2 is finished only by the acceptance in Section 13, not by a feature count.
4. This file does not override Section 3 decisions (D1 to D18) of AGENT_TASKS.md for what is already built. Phase 2 generalizes them; where it changes one, the change is recorded as a new decision (P2-D<n>) by the Architect.

## 1. Vision

Today Binaa builds one app type end to end (`store`) by composing features. Phase 2 turns Binaa into a **Feature-First platform**:

- A customer describes an app by choosing **features** (calendar, services, catalog, cart, chat, loyalty, ...). The platform checks them, composes them, and produces a real app. The customer does not have to pick an "app type".
- A **Template** is only a saved list of features (plus default settings and branding hints). It is a shortcut, never the foundation of the system.
- Starting points: **from scratch** (empty selection) or **from a template** (preselected features the customer can add to, remove from, or reconfigure).
- New features are added to a library once and become available to every existing and future app. Adding a feature never requires touching or rebuilding an "app type".
- The output is a real, buildable, maintainable Flutter project (and backend configuration), not a toy: it must run, be developable by a human later, and be exportable.

What we refuse to build: a "library" of features that only look good in a catalog (a manifest and a screenshot) but cannot be composed into a working app. A feature counts as part of the library only when it passes the Definition of Done in Section 11.

## 2. Vocabulary (use exactly these terms)

- **Feature:** an independent unit of product capability with its own UI, domain logic, data, settings, and backend module. Neutral in name and behaviour (`calendar`, not `salon_calendar`).
- **Capability:** an abstract service a feature provides or needs (for example `identity`, `catalog-items`, `schedulable-items`, `payments`). Features depend on capabilities where possible, on a specific feature only when unavoidable.
- **Manifest:** the single machine-readable description of a feature (Section 3).
- **Blueprint:** one app's composition: chosen features, their settings, branding, target outputs. Stored per app. A template is a blueprint without an app.
- **Template:** a named blueprint preset. Data, not code.
- **Resolver:** the engine that validates a blueprint and returns the final feature set or precise errors (Section 4).
- **Composer:** the engine that turns a resolved blueprint into a runnable project (Section 5).
- **Target:** an output kind (APK, AAB, web, source export).

## 3. The Feature contract

Every feature has exactly one `feature.manifest.json` (frontend package) and one matching backend module descriptor. They are the only source of truth. Existing `module.yaml` and `docs/feature-dependencies.json` are migrated into the manifest and generated from it (no duplicated truth; a test fails if two sources disagree).

Manifest fields (all required unless marked optional):

- `id`, `version` (semver), `name`, `description`, `category` (for UI grouping only).
- `requires`: list of capabilities or feature ids, each with `autoAdd: true|false`.
- `optionalWith`: features it improves when present (for example cart + coupons) with the behaviour change described.
- `conflicts`: features or capabilities it cannot coexist with, with a human reason.
- `provides` / `consumes`: capabilities and the typed events/contracts it publishes or listens to on the EventBus.
- `settings`: JSON-schema of per-app options with defaults, labels (ar/en), and which are customer-editable.
- `surfaces`: where it appears (bottom-nav tab, home section, screen routes, profile entry, settings entry), each with an order hint and a condition ("only if feature X present").
- `backend`: module name, route prefix, tables, `appId` scoping confirmation, permissions, gate id.
- `data`: entities it owns and what it reads from other features only through contracts.
- `integrations`: external services it needs (payments, maps, push, SMS) and whether they are optional.
- `targets`: supported outputs (android, ios, web, desktop).
- `admin`: the manage-screens the owner gets for this feature's content (Section 7.4).
- `quality`: links to its fake repository, tests, golden contracts.

Rules (extend the Section 10 law of AGENT_TASKS.md):

1. A feature never imports another feature. It talks through capabilities, contracts, and EventBus events. Shared code lives in `core`.
2. A feature has an in-memory fake and works in isolation (its own example app) before it is allowed in the library.
3. No customer names, no template names, no app-type words in a feature's code, ids, strings, or routes.
4. Every setting in the manifest is honoured by the feature; every behaviour switch the feature has is in the manifest.
5. Every backend table of a feature has `app_id` (D5) and every route is gated (D7, D15, D16), generated from the manifest where possible.

## 4. The compatibility (Resolver) engine

One implementation, one place (a Dart package used by compose and the wizard, with a matching backend validator so the server never trusts the client).

Input: a blueprint (selected feature ids and settings). Output: either a resolved blueprint or a list of structured errors/warnings.

It must:

1. Resolve `requires` transitively; apply `autoAdd` and report what was added and why.
2. Detect missing requirements that cannot be auto-added, with a message naming the feature and the missing capability.
3. Detect `conflicts` (direct and via capabilities) and report both sides and the reason.
4. Detect cycles and ambiguous capability providers (two features provide the same capability; the blueprint must choose one).
5. Validate settings against each schema, and cross-feature setting constraints.
6. Check target support (a feature not supported on a chosen target is an error).
7. Produce a deterministic, explained result: same input gives byte-identical output, and each included feature carries a `reason` (chosen / required by X).
8. Run the same logic in three places: the wizard (live feedback), the build request on the backend (authoritative), and CI.

Acceptance is by tests: a table-driven suite covering every rule above plus property tests (random valid subsets always resolve and compose; random invalid ones always fail with a specific error code).

## 5. The Composition (Composer) engine

Evolves `tools/compose.dart` and `docs/feature-factories.json` from Phase 1.

1. **Input:** a resolved blueprint. **Output:** a normal Flutter project: `pubspec.yaml` with only the needed packages, generated registry, generated app shell, generated routes, assets, localization, build config.
2. **Readable and maintainable:** generated code is clearly marked, deterministic, and formatted. Hand-written parts are never overwritten. The project can be opened in an IDE and developed by a human.
3. **No builder code** in the output (D9 extended): enforced by `tools/check_rules.sh`.
4. **Generated shell:** navigation, home, profile, and settings entries come from feature `surfaces` and the blueprint, not from a fixed template shell. Missing partner features simply remove the surface (never a crash, never a dead tab).
5. **Connectors are generated or declarative:** a connector is described in the manifest (events in, events out, requires). Hand-written connector classes remain only where logic is real, and are registered through the same registry.
6. **Reproducible builds:** every build records the blueprint hash, library commit sha, and feature versions in the release notes and in the app (`about`).
7. **Export:** the same composer can produce a source package (zip or git repo) with a README, the blueprint file, and build instructions, so the customer can take the project away.

## 6. Backend generalization

1. **One tenant model for every feature:** `appId` from the token only (D3), `app_id` on every feature table (D5). No more "shared tables without app_id" exceptions (D13 is retired for new modules; existing exceptions are migrated in P2-D).
2. **Generic feature gate:** a feature is enabled for an app when it is in the app's resolved blueprint. `FeatureGate` reads the blueprint through the port (D7). Every controller of every feature module declares its gate id (the D15 reflection test stays and covers all modules).
3. **Blueprint storage:** the apps module stores the blueprint (features, settings, branding, targets, versions) as a versioned record, not as a comma string. Changing it is an owner action with validation by the Resolver.
4. **Content and configuration live in the DB per app**, never in the generated app's code. A generated app reads its own settings from the backend at runtime where the manifest says it is dynamic.
5. **Migrations:** Flyway (or equivalent) is introduced before any new module ships. `ddl-auto=update` is no longer allowed on the live DB. Tested on Postgres, not only H2.
6. **Admin:** a generic admin API driven by the manifest `admin` block (collections, fields, validation, paging), replacing per-feature admin endpoints like `store-admin`. Existing `store-admin` keeps working until the generic admin passes the same acceptance tests.
7. **Limits and cost control:** per-app and per-owner build quotas, a build queue, and rate limits (needed before opening to external customers).

## 7. Frontend / platform app

**Owner decision, 2026-11-28 (two ways to build an app).** The wizard offers two paths: (a) free build, with no business type or template chosen: the customer picks the features himself; (b) the customer picks a business type (store, restaurant, services, booking, pharmacy, clinic, and so on) and the platform automatically suggests the features that fit that type; the customer can add or remove any of them before building. Automatic feature suggestion by business type is required wizard behaviour, not an extra. The suggestion is only a starting set: the result is a normal blueprint, and the Resolver still decides what is valid.

1. **Wizard (customer):** start from scratch or from a template; add or remove features; live resolver feedback (what was auto-added, what conflicts, why); per-feature settings forms generated from the manifest schema; branding (name, colors, theme, icon, splash); live preview of the composed app; choose targets.
2. **Preview:** previews the actual blueprint (the composed shell with demo data via the template-app session, D10), not a hand-built template preview.
3. **Template management:** templates are JSON presets in the library (`templates/*.json`), editable by the Owner/Architect without code changes. The wizard lists them; choosing one only fills the blueprint.
4. **Owner admin:** "Manage <feature>" screens generated from the manifest `admin` block, in Arabic first, honest empty and error states.
5. **Customer-visible honesty:** a feature that needs an integration the platform does not have yet (for example real payments) is hidden or clearly marked, never faked.

## 8. The neutral feature library

Goal: grow from about 30 to many more features, built **without app types in mind**.

1. **Audit first (P2-A):** classify every existing feature as neutral, template-specific, or needing a split. Example: `store_catalog` and a restaurant menu are both "a catalog of items with categories": the neutral feature is `catalog`; "store" and "menu" become presets and presentation settings. Output: a report plus a migration plan. Do not rename anything in the audit task.
2. **Feature design brief (required before building any new feature):** one page per feature: the user problem, capabilities provided and required, events, settings, surfaces, backend model, admin needs, which three different app ideas could use it. A feature that only one app idea can use is a template detail, not a feature.
3. **Candidate neutral features** (examples, to be refined by the audit and by the Owner, not a commitment): `identity`, `profile`, `settings`, `notifications`, `catalog`, `cart`, `orders`, `payments`, `calendar`, `bookings`, `services`, `staff`, `resources`, `reviews`, `favorites`, `coupons`, `loyalty`, `chat`, `support`, `content` (pages/news), `media gallery`, `forms`, `maps/locations`, `search`.
4. **Order of building:** by reuse value, not by app idea. Capabilities that many features need come first (identity, items, scheduling, payments).
5. Each new feature ships complete: UI, fake, backend module, manifest, admin, tests, contract goldens, docs, and passes the Section 11 Definition of Done.

## 9. Templates (presets, not foundations)

- **Owner decision, 2026-11-28:** templates are also the source of the automatic suggestion by business type in the wizard (Section 7). Choosing a business type loads its template as a suggested feature set; the customer may add or remove features, and a free build (no template) stays fully supported. The suggestion is data in the template files, never a code path that checks a type name.
- A template file lists feature ids, default settings, default branding hints, and a `description`. It contains no code and no feature logic.
- The initial presets are derived from existing app types (store, restaurant, bookings, and so on). They must be reproducible: building from a template and building from the same feature list by hand give identical output.
- Customization diff: when a customer starts from a template and changes it, the blueprint stores the template id and version and the diff, so template updates can be offered without overwriting changes.
- The Resolver and Composer have no code path that checks a template name (grep-enforced in CI).

## 10. Outputs (targets)

In priority order, each its own task with its own acceptance:

1. **APK** (exists from Phase 1; extend with branding: colors, theme, icon, splash).
2. **Source export** (zip or git repo with README and blueprint).
3. **AAB with real signing** for Play Store (keystore handling, secrets never in repo).
4. **Web build** of the generated app.
5. **iOS** (an ipa or an iOS build for delivery). Official target by Owner decision, 2026-11-28. Requirement, recorded explicitly: the build pipeline needs a macOS machine (for example a macOS runner) with the Apple signing setup; Linux runners cannot build iOS.
6. **Desktop** (Windows and macOS), a later target. Official by Owner decision, 2026-11-28.

Owner decision, 2026-11-28: iOS and desktop are part of the final shape of the platform, not optional. The priority order above stays (APK, source export, AAB, web, iOS, desktop); the manifest `targets` field already prepares for them.

## 11. Quality gates and Definition of Done

**Feature Definition of Done** (all required before a feature counts as part of the library):
manifest valid and consistent with code; isolated example app runs; fake repository; backend module with `app_id`, gate, and OwnershipGuard; tests (unit, widget, MockMvc with 201/400/401/403/404 and isolation); admin screens; Arabic/RTL text; contract goldens shared between repos with matching sha256; passes analyze with zero issues and `check_rules.sh`; documented in its design brief; appears in the composition matrix below and passes it.

**Composition matrix in CI (FE-10 becomes mandatory):** for every release of the library, compose and `flutter analyze` (and build for a sample): each template preset, each feature alone, each declared conflict pair (must be rejected by the Resolver), and N random valid subsets (N grows with the library, seeded and logged for reproducibility). A red matrix blocks merge.

**Backend matrix:** the same blueprints run through the tenant-isolation and gate acceptance tests (AT-1 to AT-7 generalized), on Postgres.

**Honesty gate:** nothing in the UI, the wizard, or the docs claims a capability that does not exist.

## 12. Phase 2 tasks (opened one at a time by the Architect)

Statuses and evidence exactly as in AGENT_TASKS.md. Dependencies in brackets. Priority P0 blocks Phase 2 acceptance; P1 can be cut.

- **P2-A Audit (P0).** Report of all existing features and templates: neutral / template-specific / split needed; shared tables; hard-coded template names; capability candidates. Max 80 lines, every claim with a file path. Acceptance: Architect verifies the report.
- **P2-B Manifest and capability model (P0) [P2-A].** Define the manifest schema (JSON schema file), capability catalog, migrate the existing features' `module.yaml` and `feature-dependencies.json` into manifests with generated compatibility files. Acceptance: schema validation of all manifests in CI; consistency test; no behaviour change in the Phase 1 store build.
- **P2-C Resolver (P0) [P2-B].** Dart package plus backend validator with the same test vectors (shared JSON test vectors in both repos, sha256-matched). Acceptance: Section 4 rules covered, property tests green.
- **P2-D Backend generalization (P0) [P2-B].** Blueprint storage, generic gate from blueprint, remaining modules scoped by `appId`, retire D13 exceptions, Flyway, Postgres test lane. Acceptance: generalized AT-1..AT-7 on Postgres.
- **P2-E Composer v2 (P0) [P2-C].** Generated shell from `surfaces`, declarative connectors, reproducible build metadata, source export. Acceptance: store and one non-store preset compose, build, and run from the same engine with no template-name branch.
- **P2-F Generic admin (P0) [P2-B, P2-D].** Manifest-driven admin API and screens; `store-admin` parity tests. Acceptance: store admin acceptance tests (AT-5, AT-6) pass through the generic admin.
- **P2-G Wizard v2 (P0) [P2-C, P2-E].** From scratch or template, live resolver feedback, settings forms, branding, blueprint preview, templates as JSON presets. Acceptance: widget tests plus an end-to-end run on a real phone.
- **P2-H Convert the existing templates (P0) [P2-E, P2-F].** Restaurant and bookings (and the rest) rebuilt as presets over neutral features; legacy build path removed. Acceptance: each preset matches its old behaviour in an Owner-run E2E.
- **P2-I First new neutral features (P0) [P2-E].** Two or three features built from design briefs without any app type in mind (suggested: `calendar`, `services`, plus one the Owner picks); each passes the Definition of Done and is combined in at least two different app ideas. This is the proof that the model works.
- **P2-J Composition CI matrix (P0) [P2-C].** Section 11 matrix wired into CI (supersedes Phase 1 FE-10).
- **P2-K Branding and outputs (P1) [P2-E].** Colors, theme, icon, splash reach the build; real signing and AAB; web target.
- **P2-L Open-platform readiness (P0 before external customers) [P2-D].** Build queue, per-owner quotas, rate limiting, monitoring, security review, terms of use, backups, `JWT_SECRET` and secrets policy, cost model.
- **P2-M Beta (P0 before general opening) [P2-L].** A real external customer builds and installs an app with no one helping; findings become R2-style fixes.

Suggested order: A, B, C, D (parallel with C), E, F, J, G, H, I, then K, L, M.

## 13. Phase 2 acceptance (when the platform counts as "Feature-First")

All of these, shown on real runs and real phones:

1. A blueprint built from scratch (no template) with a feature mix that no template contains composes, builds, installs, and works end to end, with data isolated per app.
2. The same engine builds at least three different app ideas from presets, with no code branch on a template name.
3. The Resolver blocks a conflicting selection and auto-adds a missing dependency, with clear messages, in the wizard and on the backend.
4. A new neutral feature is added to the library by one design brief, one manifest, one backend module, and its tests, and becomes selectable in the wizard without editing the Composer, the Resolver, the wizard, or any template.
5. The generated project can be exported as source, opened, and run by a developer.
6. The composition matrix and backend isolation suite are green on Postgres.
7. An external customer completes the beta flow alone.

## 14. Rules for agents in Phase 2

- No big-bang rewrite. Every task keeps the Phase 1 store build working; run the store E2E subset after each merge into the integration branch.
- Prefer deleting special cases over adding them. If you add a branch on a template name or an app type, the task is rejected.
- One task, one commit (as before). Large generated outputs go to `docs/evidence/`.
- Cost stays zero unless the Owner approves otherwise; no new paid service, no new secret in the repo.
- When the vision and reality disagree, write the question in `docs/PHASE2_TASKS.md` Section "Questions for the Architect" and continue with another task. Never guess.

## 15. Open questions for the Owner (answer before the matching task starts)

1. Which first app ideas beyond store/restaurant/bookings should the presets prove (P2-H, P2-I)?
2. Which third neutral feature besides `calendar` and `services` should P2-I build?
3. iOS and desktop: ANSWERED by the Owner on 2026-11-28 (both are official targets, P2-K). Still open: the macOS build machine and the Apple signing setup.
4. Will customers publish to Play Store with their own accounts (affects signing and AAB design)?
5. Pricing and limits model for external customers (affects P2-L).
