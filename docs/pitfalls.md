# Pitfalls: what went wrong, why, and how it is avoided now

Each item was found in this project. Sources: TESTS.md and PROGRESS.md.

| Problem | Cause | How it is avoided now |
|---|---|---|
| Fake preview shells and dead controls (buttons that went nowhere, tabs with no screen) | Preview drawn from static layouts | Preview shells are per template and only draw tabs whose route exists (`preview_shell.dart`). Unwired buttons are hidden, not shown |
| Endless spinner when the network or backend failed | Transport errors were not turned into app errors | Core turns transport failures into `ApiException`; every loading cubit has `retry()`; screens show an error plus a retry button (`ErrorRetry`) |
| 401s and a `guest-user` id after sign-in | Features loaded before the session existed, or kept a guest id | Host loads booking/store features after sign-in; features keep the signed-in user id. Live checks read API statuses from the browser |
| Fake-repo tests passing while the live app failed (401, CORS, outage) | Tests use fake repositories | Every screen gets a live check on the deployed site, reading call statuses, not only unit tests |
| CORS blocked PATCH (reschedule) | Backend CORS config lacked the method | Found by live check, fixed on the backend, re-verified live |
| Guessed or hardcoded icons and images | Content decided in the client | Icons/images come from backend `iconKey`/`imageUrl`. The 26 icon keys are locked by a test against the backend list. Unknown key shows a neutral placeholder |
| Chips and rows clipped on a phone | Layout checked on desktop width only | Fixed-width chip row; live phone-viewport (390x844) check is part of "done" |
| RTL tab order reversed, double bottom bar, leaving the preview after a reschedule | Preview shell ignored direction and nested a second bar | Fixed in the shell; covered by shell tests and a live check |
| Duplicate apps on double tap of the final wizard button | Create ran twice | Wizard creates once (`_created` guard), unique app ids |
| Copy that implied things that do not exist (paid, built, refunds, "demo") | Optimistic wording | Honest wording rule (README 15, 29): drafts not builds, "قريبًا" for unbuilt, no refund claims |
| Static order-tracking map and simulated courier status | Not built yet | Listed as a known gap in PROJECT_CONTEXT.md; must not be described as real |
| Wrong combinations of features | No dependency model | `docs/feature-dependencies.json` plus `tools/check_dependencies.py` in `check_rules.sh`; server validator to enforce |
| Deploy confusion: which build is live | Zip checksum vs file checksum | Compare the served `main.dart.js` checksum to the one inside the zip, then confirm on the live site with a screenshot |
| APK download crashed the backend container | Backend buffered the file | Do not call the APK download endpoint until the streaming fix is deployed |
| Backend free tier sleeps and rate-limits | SnapDeploy free tier | Lazy per-template data loading; calls per page load is a review criterion (ROADMAP.md) |
| Secrets in git | Risk | Never committed. Push uses a short-lived token deleted right after; the database credential is never copied |
| Codemods leaving analyzer info issues in other packages | One package checked | After any codemod run `flutter analyze` on every package; zero issues including info |
| Generic English "Request failed" on the bookings home when the token expired (401) | The client turned every non-2xx without a message into a generic error and never treated 401 as a session event | `HttpApiClient.onSessionExpired`: a 401 on a request that carried a token signs the user out once and shows the sign-in screen with "انتهت الجلسة. سجّل دخولك من جديد.". Login failures (401 without a token) keep the backend message. The generic fallback is Arabic. Covered by core tests; not yet verified live |
| Venue/clinic cards and search results do nothing when tapped | Features emit `BookingVenueOpened` / `BookingSearchVenueSelected`, but no host listener maps them to a screen; one venue id (`bvn-elegance`) is hardcoded in the home screen | PARTLY FIXED (local, unverified live): the booking home venue card now opens a venue detail (`GET booking-catalog/venues/{id}`, id from the tapped card, no hardcoded id) with its services and specialists. Still open: search-result venue taps (`BookingSearchVenueSelected`) wait for backend step 3; the home still opens `bsvc-haircut` from the promo/featured service |
| Search does not filter while typing (booking search) | `onSubmitted` only, and the text controller is recreated on every build | Not fixed. Debounced search-as-you-type with a stable controller |
| Signing out inside an app preview signs the owner out of the whole platform | One shared session and token for the platform and the previewed app | Not fixed. See the separation plan in PROGRESS.md |
