# TESTS.md - living test record

Read this at the start of every session. Update it in the same commit as any
change that affects tests. Nothing is marked passed unless it was run and
the output was read.

## Where we stopped (27 Nov, ~05:25)

- Unit and widget tests: green locally for orders (20), app composition
  (305), analyzer clean. Full CI matrix (33 jobs) green on 083b50d.
- Live site checks done on the deployed web build (phone viewport, real taps).
- Fixes after c862916 are local and NOT yet re-verified live (checkout
  address, view-cart bar, startup calls). They count as unverified until a
  new build is deployed and checked.

## Live checks log

| Date | What | Result |
|---|---|---|
| 27 Nov | 24 routes after sign-in (c862916 build) | PASS, all 200 |
| 27 Nov | Restaurant order flow: menu, dish, cart, checkout, confirm | PASS, POST orders 201, cart 204, order persisted |
| 27 Nov | Checkout content | FAIL: hardcoded address and "فيزا ٤٢١٠" (fix local, unverified) |
| 27 Nov | Order tracking | FAIL: map is a static drawing, courier status is local simulation |
| 27 Nov | View-cart bar after add-to-cart | FAIL: missing (fix local, unverified) |
| 27 Nov | Startup calls before session | FAIL: one extra 401 per feature (booking-branches, chat, reminders, menu) using guest-user (fix local, unverified) |
| 27 Nov | Theme-mode screen | DOUBT: shows light selected on the dark platform |

## CI

- ci.yml: rule-11 check with negative fixture, per-package analyze and test
  with path filters, Flutter pinned 3.50.1. First runs failed (empty matrix,
  analyzer infos), fixed. 45927320972 green 33/33.
- Nightly cron has not run yet. Dependabot pub update: PRs not reviewed.

## Not done yet (tap-tests and checks)

- Booking wizard tap-test on the live site.
- Component editing tap-test.
- App rename and delete tap-test.
- Playwright nightly scripts, OpenAPI contract check, composition matrix.
- Light theme of generated apps on a real device.
- Real device test of the APK flow after the latest changes.

## Doubtful items that could cause problems

1. Pre-session startup calls (fix local, unverified).
2. Theme-mode default shows light while the platform is dark.
3. Platform apps list is stored on the device only.
4. Platform preview does not apply an app's theme.
5. Template and component lists are hardcoded in the platform app.
6. Tests with the Fake repositories hid the 401 and guest-user bugs. Only
   live checks reading backend statuses caught them.
7. Heavy parallel `flutter test` can fail loading; passes when run alone.

## Rules for adding entries

Date, what was run, exact result, and where the evidence is. A fix is listed
as verified only after a live re-check on the deployed build.
