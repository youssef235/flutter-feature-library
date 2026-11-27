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
- Add `schemaVersion` to every `module.yaml` and make the generator read it
  (criterion 2).
- Composition tests for the common combinations (criterion 3).
- Roles: define the role field in the session contract (criterion 5).
