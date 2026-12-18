# flutter-feature-library

A growing library of **independently composable Flutter features**. The bet
behind this repo: apps should be assembled from pre-built, tested feature
modules - not regenerated from scratch every time. Each feature works on its
own and snaps into any host app that speaks the contract below.

## Layout

```
core/            app_core - shared foundation: event bus, navigation, ApiClient
                 (with multipart upload), storage, theme tokens
features/<id>/   30 independent feature packages (see docs/feature-dependencies.md
                 for the full list, what each needs and what is customizable)
app/             banna_app - the platform host (wizard, dashboard, previews)
design/          reference PNGs, the source of truth for UI
docs/            feature-dependencies.json/.md (generated), flows.md, vision.md, pitfalls.md
tools/           gen_app.sh, check_rules.sh, check_dependencies.py
```

## Live

- **Web build (production):** https://www.benaa.site - the official address of
  the platform, and the only one to share or to put in a document, an OAuth
  client or a screenshot. It is served by the Cloudflare Pages project
  `app-builder-demo`, whose own host `app-builder-demo.pages.dev` is the
  underlying project address, not the product: the bootstrap guard in
  `app/web/index.html` sends it to the custom domain, because an app opened on
  that origin cannot finish Google sign-in (the origin is not on the OAuth
  client). Cloudflare Pages has no domain-level redirect in `_redirects`, so
  the guard is keyed on the hostname. A bundle is published from a build made by
  `tools/build_web.sh <backend host>`, which stamps `version.txt` and
  `window.__BUILD` with the short sha; if the live `version.txt` is not the
  commit that was published, the deploy cannot be identified and is not done.
  `netlify.toml` is a leftover and is not used.
- **Backend API:** https://app-builder-backend-8b270.containers.snapdeploy.app
  (SnapDeploy free tier - sleeps when idle, first visit wakes it in ~60-90s)

Backend: [app-builder-backend](https://github.com/youssef235/app-builder-backend)
- the Spring Boot parallel track (rule 11). Every feature's server side
lives there, tested against the contract its Flutter feature declares.

## Standing rules (read first)

**Every work session on this repo starts here: read this file and
PROGRESS.md fully before any change or new feature, verify the planned work
conflicts with nothing in them, then work.** This is the unbreakable first
step - it is how the project stays consistent even when whoever works on it
has zero prior context.

1. **Clean Architecture is the core standard.** Every feature is strictly
   layered `data/` / `domain/` / `presentation/` under `lib/src/` - data
   (repository implementations, DTOs), domain (entities, repository
   contracts), presentation (Cubit, screens, widgets) - and documented in
   its own README.
2. **State management: Bloc/Cubit** - Cubit where a full Bloc is overkill.
3. **Backend pairing: Spring Boot.** Data layers are designed against the
   platform's Spring Boot REST API: DTOs isolated from domain models, Spring
   error shapes surfaced, tokens handled through the core `ApiClient`.
4. **Composability is the hard rule** - the contract below is never broken.
5. **Accuracy over speed.** One or two precise features a day beat five
   sloppy ones; the daily target is quality-gated, not quota-gated.
6. **Conflict-watch before every push:** version conflicts, feature-to-feature
   composition conflicts, backend integration conflicts. Every new feature is
   composition-tested in the host app mounted with the existing features.
7. **Rules apply retroactively** - anything already pushed that breaks a rule
   gets fixed in the next batch.
8. **Production grade.** Real projects get built on this library. Deep
   self-review (edge cases, races, error paths) and tests before each push,
   as if an external senior review will follow.
9. **Every feature has a declared configuration contract.** Composition plus
   configuration: each feature exposes a typed config object passed at mount
   time (`AuthFeature(config: ...)`) so every assembled app customizes it
   without touching code - e.g. auth by email, phone, name+password only, or
   social login; payments online, cash only, or both. The options are
   documented in the feature's README.
10. **PROGRESS.md is updated with every push.**
11. **The backend is a parallel track** (Youssef, 26 Nov 2026). A feature is
    not done when its Flutter side is done: it also gets its Spring Boot
    backend in the separate backend repo (same standards: Clean
    Architecture, tests, documented API contract), and frontend and backend
    are tested together. Time between feature batches goes to integration
    testing: composing finished features together, backend+frontend
    integration, swapping screens and trying different module combinations,
    with pass/fail results recorded. Feature order: the core features every
    app needs first, then specialized ones (services, analytics, delivery,
    finance...).
12. **Presentation is pure UI - zero logic (Youssef, 26 Nov 2026).** Screens
    and widgets are completely separated from any logic: no business rules,
    no API calls, no data formatting or derivation, and no direct service or
    repository access anywhere in the widget tree. A widget only renders the
    state its Cubit emits and forwards user events back to it, and all
    colors/typography/spacing live in one isolated theme layer per feature.
    Reason: a future option will send design files to an AI plugged into the
    system to improve each app's design per the client's wishes, and those
    edits must touch ONLY the app's design layer without touching any other
    layer. A widget found holding logic is refactored in the next batch
    (rule 7).
13. **Architecture and code cleanliness are a hard bar, frontend and backend
    (Youssef, 26 Nov 2026).** Same weight as composition testing. Clean
    layering, clear naming, strict separation of concerns, no shortcuts
    taken for speed. If a shortcut is the price of shipping, do not ship:
    slow down and write it clean (rule 5 applies). Code that an external
    senior reviewer would flag for architecture or cleanliness does not
    merge; it gets rewritten in the same batch.

14. **Design PNGs are the source of truth** (Youssef, 26 Nov 2026). Every
    screen and feature implementation follows the design PNGs in `design/`,
    not text descriptions of them. Match them exactly (colors, spacing,
    shadows, icons, typography) with no dilution. Screenshots of the result
    are compared to the PNG before anything is shown or deployed.
15. **This is the real, market-ready product (منصة بَنّاء), not a demo.** No
    "demo" branding anywhere on screens, titles or copy; the product name is
    بَنّاء. The quality bar is production everywhere: visuals, copy, flows.
16. **Screens without a design reference** are designed by us: modern,
    eye-catching, very easy UX - the bar is "easier than FlutterFlow", with
    a beautiful drag-and-drop feel. A new design is shown for approval
    before it is treated as final.
17. **Nothing goes live without the user's approval** of the screenshots.

### Architecture rules (user directive, 27 Nov 2026)

These come from the user's architectural review. They govern all new code and
the migration of old code, in both the Flutter repo and the backend, and are
part of the MVP foundation.

18. **No duplicate feature copies.** One feature per capability. A different
    app type (restaurant, store, booking) configures the same feature through
    tint and config, as `addresses` does. Never create a `store_x` copy of `x`.
    The existing `store_*` packages (cart, catalog, coupons, favorites, orders,
    support) are debt to merge into their base features.
19. **Real composition.** A generator (`compose.dart`) writes the host for each
    scenario, importing only the selected features. The host must not import
    every feature, and runtime switches such as `BANNA_FEATURES` are not
    composition. Generated apps carry only what the user chose.
20. **One dynamic theme layer.** Features take every color, radius and text
    style from the shared theme in `app_core`, driven by the app's theme config
    (`primaryColor`, `secondaryColor`, more keys later). No hardcoded
    `Color(0x...)` or `Colors.*` inside features. The same config applies in
    previews and in built APKs.
21. **Shared core utilities.** Arabic digit and number formatting, `Money`,
    date helpers and a `Result`/error type live in `app_core`. No feature may
    define its own copy of a formatter. Amounts are `Money` (integer minor
    units), never `double`. Time comes from an injectable clock, not
    `DateTime.now()` inside widgets.
22. **Clean event contracts.** Events carry data (ids, amounts, timestamps),
    never UI strings such as labels. Every event has a `schemaVersion`.
23. **Generated `compatible_with`.** The list in `module.yaml` is produced from
    CI composition results, not written by hand.
24. **CI tests every push.** `ci.yml` runs analyze and test per feature
    (matrix, path filters on push, full matrix nightly) and composition
    scenarios, including a negative scenario that must fail loudly on
    conflicts or missing `requires`. A build must not ship without green tests.
25. **Backend follows the same spirit.** One module per capability, shared
    types in `common`, no per-template copies, contract tests for every API the
    Flutter side reads.

### Product directives (owner, 27 Nov 2026)

26. **All generated-app content comes from the backend and is controlled from
    the dashboard.** Names, icons, images, categories and prices are never
    hardcoded in a feature. A feature is complete only with its frontend,
    backend and dashboard parts.
27. **Responsive, web-first.** The platform and the generated web apps must
    work on a phone viewport and on a wide desktop browser. A screen counts as
    done only after a live check at phone size.
28. **Mandatory dependencies.** Features that cannot work alone (a purchase
    needs cart and catalog, booking needs a specialist choice, no sign-up
    without sign-in) declare it in `docs/feature-dependencies.json`; the
    platform rejects incomplete combinations. Customization lives in the
    sub-parts. Features still never import each other (rule 11).
29. **Precision over speed, no exaggeration.** No marketing wording, no claim
    that a capability is paid, built or real when it is not. Unbuilt things
    show a visible "قريبًا". Failed loads show an error with a retry.
30. **Hardening first.** No new templates or websites until the base is
    verified on the owner's phone on the deployed site.

## Screen map

SCREEN_MAP.md is the living master inventory of every screen in the project:
the platform (builder web app), the generated app per template, and the
generated admin dashboard. Update it with every new feature or template.

## The composability contract

Three rules keep every feature independently composable:

1. **One shared core.** Features depend on `app_core` for theme/design
   tokens, networking (`ApiClient`), storage (`KeyValueStore`), the event
   bus and navigation contracts. Features never rebuild these themselves.
2. **Features never import each other.** Cross-feature communication happens
   only through `EventBus` events (each feature declares its outgoing events
   in its public API) or through the host app's routing.
3. **One declared public API per feature.** Each feature exposes a single
   barrel file (`feature_<name>.dart`) exporting its `FeatureModule` and its
   event contracts. Everything under `lib/src/` is private.
4. **Clean Architecture inside every feature.** `lib/src/` is layered into
   `data/` (repository implementations, DTOs), `domain/` (entities,
   repository contracts - pure Dart) and `presentation/` (Bloc/Cubit state
   management, screens, widgets). Data layers are designed against the
   platform's Spring Boot REST API.
5. **Composition is tested, not assumed.** A feature is only done when the
   host app mounts it alongside the existing features and every test passes.
   Accuracy over speed: one or two precise features beat five sloppy ones.

## Module manifest (adopted guidance, 26 Nov 2026)

> **P2-B update (29 Nov 2026).** The source of truth is now
> `features/<id>/feature.manifest.json`, validated by
> `docs/feature.manifest.schema.json` and `docs/capabilities.json` (the capability
> catalog). `features/<id>/module.yaml` and `docs/feature-dependencies.json` are
> **generated** from the manifests: edit the manifest, then run
> `python3 tools/manifests.py --write` and `python3 tools/check_dependencies.py --write`.
> `tools/check_rules.sh` (and CI) fail when a manifest is invalid or a generated
> file differs from its manifest. What is not per feature (semantics, template presets,
> feature order) lives in `docs/feature-dependencies.base.json`. The `module.yaml`
> description below is still the format of the generated file.
>
> **UI strings are keys, never inline.** The manifest has a `strings` block (`catalog`: key to `{en, ar}`, keys start with the feature id) and the `admin` block refers to strings by `{"key": ...}`. Definition of Done for a feature: `admin` declared and `strings` declared with `coverage: full`. Features that predate the rule are listed in `docs/feature-dod-baseline.json`; the list may only shrink, and `tools/manifests.py` fails for any other feature that does not meet it.

Every feature ships a `module.yaml` at its package root - a machine-readable
manifest. It is the contract the platform's composition engine will resolve
builds from, and the human-readable statement of what the feature needs and
provides.

```yaml
module:
  id: auth
  name: Authentication
  version: 0.1.0
  schemaVersion: 1             # manifest format version; bump only on breaking format changes
  category: core
  dependencies: [core]          # packages it builds on (app_core is "core")
  compatible_with: []           # features proven to compose with it
  conflicts: []                 # features it must never be mounted with
  provides: [user_identity, auth_service]
  requires: []                  # capabilities another module must supply
  files: [lib/]                 # paths the composition engine mounts
  configuration:                # typed config passed at mount time (rule 9)
    identifier_mode:
      options: [email, phone, name_password, social]
      default: email
```

Standards:

- Every new feature ships its manifest from day one; existing features get
  theirs retroactively (tracked in PROGRESS.md).
- `version` is semver, bumped with every behavior change. The manifest is
  the source of truth for what a build resolved.
- A `requires` entry must be satisfiable from another module's `provides`.
  Unresolvable selections are composition errors, caught before build time.
- Dependency resolution is declared, never improvised during assembly: a
  missing dependency is auto-added, requested from the user, or served by a
  declared degraded mode (e.g. guest mode) - and the manifest says which.

## Feature dependencies (adopted guidance, 27 Nov 2026)

Some features cannot work without others (a purchase needs the cart and the
product catalog, booking needs a specialist to choose, sign-up ships with
sign-in). `docs/feature-dependencies.json` is the machine-readable map: per
feature the mandatory `requires`, the recommended `suggests`, `conflicts`, and
the `customizable` sub-parts (module.yaml options such as notifications on/off
or a search bar). `docs/feature-dependencies.md` is generated from it with
`python3 tools/check_dependencies.py --write`; `tools/check_rules.sh` fails when
a feature has no entry, a reference is unknown, requirements form a cycle, or a
template preset does not satisfy its own requirements. Every new feature adds
its entry in the same commit. The platform build validator rejects an incomplete
combination (FEATURE_DEPENDENCY_MISSING) instead of building it.

## Version locking (adopted guidance, 26 Nov 2026)

Builds are reproducible: a build never pulls "latest". Library releases are
tagged, and the platform records a lockfile per build - every module and
package version used. Inside this repo today: the host app pins feature
packages by path, and manifest versions move only with reviewed pushes.

## Platform direction (future scope - adopted guidance, 26 Nov 2026)

Recorded direction, not current library scope. From the strategy
consultation Youssef shared on 26 Nov 2026:

- **Phased roadmap:** (1) core platform - module registry, manifests,
  dependency resolver, project generator, APK build; (2) first app
  templates (e-commerce, restaurant, booking) on top of the shared modules;
  (3) user experience - theming editor, module picker, smart configuration,
  preview, build history; (4) delivery - APK/AAB + source download,
  generated backend when needed, docs, automated tests; (5) expansion -
  advanced developer mode, iOS, custom modules, marketplace, agency
  workspace, AI-assisted generation.
- **The composition/integration engine** (module registry, dependency
  resolver, code generator, schema/migration manager, compatibility tests)
  is platform-side and gets built with the platform backend. This repo
  feeds it manifests and pinned versions.
- **Build orchestration** (queue, isolated Docker workers), billing tiers,
  hosting, secrets management and store signing are platform scope,
  recorded here as future direction only.
- **Honest competitive positioning:** not "a new FlutterFlow". The pitch:
  turn a business idea into a production-ready app from tested, reusable
  modules - customize it, generate it, own the source code. We compete on
  speed, simplicity and the finished result for non-developers and repeated
  business apps; free-form visual editing stays FlutterFlow's edge.

## Composing features in a host app

```dart
final eventBus = EventBus();
final context = FeatureContext(eventBus: eventBus, storage: InMemoryKeyValueStore());

final features = <FeatureModule>[
  AuthFeature()..init(context),
  // new features get added here - nothing else changes
];

MaterialApp(
  theme: AppTheme.light(),
  routes: {for (final f in features) ...f.routes},
);
```

`app/` is a working example: it runs the auth feature and reacts to
`UserSignedIn` by swapping in its own home screen.

## Adding a new feature

1. `flutter create --template=package --project-name feature_<name> features/<name>`
2. Depend on `app_core` via `path: ../../core` - and on nothing outside the
   package except pub packages.
3. Implement `FeatureModule` (`id`, `title`, `routes`, `initialRoute`,
   `init(FeatureContext)`).
4. Declare incoming/outgoing events in the barrel file's doc comment.
5. Add tests (`flutter test` must pass in the feature directory) and a
   feature README.
6. Ship its `module.yaml` manifest (see the Module manifest section).
7. Wire it into `app/` to prove it composes.

## Development

```bash
cd core && flutter pub get && flutter test
cd features/auth && flutter pub get && flutter test
cd app && flutter pub get && flutter test && flutter run
```

## Features

All 30 packages, their mandatory dependencies, suggested partners and
customizable parts are in `docs/feature-dependencies.md` (generated from
`docs/feature-dependencies.json`). The step-by-step user flow per template is
in `docs/flows.md`. PROGRESS.md and TESTS.md hold the tracker and the test
record.
