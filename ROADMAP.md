# ROADMAP (Flutter side)

Source: the owner's project and technical roadmap of 27 Nov 2026, as relayed
by the main agent. This file keeps only what touches the Flutter library.
Detail lives in the backend repo's ROADMAP.md and REQUIREMENTS.md.

These are standing review criteria. Every feature and every change is checked
against them before it is committed.

1. Manifest stays abstract. `module.yaml` describes a feature in data
   (capabilities, configuration, compatibility). It never names Flutter
   widgets or classes. The composition engine must work without Flutter.
2. `schemaVersion` per manifest. Each `module.yaml` carries its own schema
   version, as events already do, so older apps keep resolving.
3. Composition tests for common feature combinations. The app's composition
   tests cover the combinations clients actually pick (for example
   restaurant, store, booking with the core four), and CI runs them.
4. Big upgrades are never forced on existing apps. A client app stays on its
   locked versions (`pubspec.lock`) until the client opts in. Upgrades are
   tested on a branch with the full CI first.
5. Roles from day one. Features take the user's role from the session and
   check it. No feature assumes a single role. The admin dashboard is a role,
   not a separate codebase.
6. Zero hardcoded data. No address, payment method, name, price, list or
   count lives in the code of a shipped screen. Everything comes from the
   backend or from the app's config. Known violations (found 27 Nov live
   check): checkout address and payment method; template and component
   lists in the platform app; the order tracking map and courier status.
7. Zero manual maintenance. Dependency PRs, failures and fixes arrive
   automatically (Dependabot, CI matrix, nightly run, issue on red).
8. Honest status. A screen is "done" only after it was checked on the live
   site on a phone-size viewport with real taps.

## Open items tied to these criteria

- Fix the hardcoded checkout address and payment method (criterion 6).
- DONE in files, generator not yet reading it: `schemaVersion` in every `module.yaml`
  (criterion 2).
- Composition tests for the common combinations (criterion 3).
- Roles: define the role field in the session contract (criterion 5).

## Test automation (owner decision, 27 Nov)

1. Composition test matrix: test apps that combine the common feature
   combinations, run in CI. Major upgrades are never forced on existing apps.
2. The manual live checks (24 routes, order flow, booking wizard) become
   Playwright scripts that run nightly, coordinated with the backend repo.
3. The frontend is validated against the backend's OpenAPI contract in CI.
4. Budget: the private repo has 2000 CI minutes per month. Fast tests run on
   every push, heavy end-to-end runs nightly.

## Further roadmap details (from the owner's roadmap document)

- The manifest is fully abstract (data, operations, logical screens, no
  Flutter widgets) with `schemaVersion`; one renderer per target.
- The API base URL is a build-time setting, also for self-host.
- CI builds an AAB next to the APK, with a per-app signing key, designed for
  limited free CI minutes.
- All business logic lives in the backend. The app only displays and
  requests. Zero hardcoded data.
- Each app has a light theme, verified on a real device before anything is
  called "available".
- iOS is a later experiment only (`flutter build ipa --no-codesign`).
  Nothing is advertised before it passes. The repo stays private.
- Web: no Flutter Web for marketing sites. The payment contract must support
  mobile and web.
- AI assistant: UI and design only, isolated, with no access to the backend,
  business logic or keys.

## V2 feature standard (parent relay of Youssef's strategy doc, 27 Nov)

Every feature is formally described by 14 components: manifest, description, version, Flutter UIs, DB/tables, backend APIs, business logic, admin dashboard components, permissions, dependencies, conflicts, configuration, tests, docs.

Standing criteria:
- module.yaml declares `dependencies` and `conflicts` (extends schemaVersion work). A validation engine blocks a build with a missing dependency. Example: orders requires users, products/services, delivery addresses, notifications.
- Versioning per feature with rollback. No breaking upgrade is forced on an existing app (a generated app pins feature versions).
- Plan: (1) add `version`, `dependencies`, `conflicts`, `permissions` keys to module.yaml and the schema, (2) fill them for the 29 features, (3) a CI check that dependency names resolve and no conflict pair is selected together, (4) generator reads them (compose.dart, not built yet).

## Standing criterion: API calls per page load (found 27 Nov)

SnapDeploy limits the shared containers.snapdeploy.app domain to 100 requests per minute per IP per app. The 429 page has no CORS headers, so the browser shows "Failed to fetch" and the app looks dead. A cold start of the host app makes 23 calls, which is too many for shared mobile or office IPs.
- Target: at most 8 calls at startup. Load a feature's data when its screen first opens, not at app start. Dedupe and cache config (home, branches, catalog) for the session. No polling loops, no per-widget fetches.
- Add a startup call-count assertion to the Playwright/live check (count `/api/v1` calls after load).
- Live test intensity stays under 100 calls per minute (a few page loads per minute).
- Real fix for production is a custom domain with no limit. Parked: costs money, conflicts with zero-cost for now.
