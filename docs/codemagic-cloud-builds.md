# Cloud builds through Codemagic (backend contract)

Goal: the site's download buttons (APK and iOS) are served by a Codemagic build while GitHub
Actions credit is out. The Codemagic API token is a SECRET and lives only in the backend.

## Where things live
- Secret: backend environment variable `CODEMAGIC_API_TOKEN` (Spring property `codemagic.api-token`
  read from it). Never in the repo, never in a response, never in a log line, never in browser code.
  On the laptop that is an environment variable of the `BinaaBackend` service, set by the owner in
  his own PowerShell; on the paid server later, that server's env settings.
- Non-secret config: `codemagic.app-id` (`6b11fc1ef4f049862e4ed352`), `codemagic.branch` (`main`).
- Frontend: no token, no Codemagic URL. It keeps calling the existing build routes.

## What the backend does (same routes, new dispatcher)
Replace the GitHub-dispatch step behind `POST /api/v1/apps/{userId}/{appId}/build` with:
1. Load the app from the DB (the caller already passed the existing ownership check). Take the
   template, components, name and settings from the DB, never from the request body.
2. `POST https://api.codemagic.io/api/v3/apps/{codemagic.app-id}/builds`, header `x-auth-token`,
   body `{workflowId, branch:"main", labels:["app:<appId>","platform:<p>"], environment:{variables:{
   BANNA_APP_ID, BANNA_APP_NAME, BANNA_TEMPLATE, BANNA_FEATURES (comma list), BANNA_THEME_MODE,
   BANNA_PRIMARY, BANNA_SECONDARY, API_BASE_URL}}}`.
   `workflowId` = `android-apk-app` (platform android) or `ios-app-unsigned` (platform ios); both
   exist in `codemagic.yaml` and call `tools/ci_app_build.py`, which re-validates every variable.
3. Store the returned Codemagic build id on the platform build record. Map Codemagic status to the
   platform's states (queued/running/success/failed); keep the existing `progress` shape if present.
4. Status route: `GET https://api.codemagic.io/api/v3/builds/{id}`; refuse a build whose labels do
   not include `app:<appId>`.
5. Download route: take the artifact URL from the build (`android-app.apk` or `ios-app-unsigned.zip`),
   `POST https://api.codemagic.io/artifacts/{secureFilename}/public-url` with `{expiresAt: now+600s}`
   and return that short-lived URL in the existing `download-link` response shape.
6. Guards: one running cloud build per user; a monthly cap (default 60) so the 500 free macOS
   minutes (about 5 min per Android build, about 3 per iOS build, measured) last; on a Codemagic
   error return a generic 502, never the Codemagic body or token.
7. iOS result is an UNSIGNED `Runner.app` zip. It cannot be installed on a device until signed
   with an Apple developer identity. The site must say so on the button.

## Verified and not verified
- Verified (docs.codemagic.io/rest-api, help.codemagic.io API v3 article, today): request shape of
  "start build" with `environment.variables`, the `x-auth-token` header, artifact public-url.
  Verified by real builds: workflows `android-apk-store` (about 5 min, 53 MB APK) and
  `ios-nocodesign-store` (about 3 min) succeed on the free plan.
- NOT verified: the exact response field names of build status, labels and artifacts in v3
  (the reference code reads them defensively); a real API-started build; Arabic app names through
  environment variables on Codemagic; the monthly counter under the real backend.

## Reference and tests
`tools/cm_reference/cm_builds.js` is a runnable spec of steps 1-6 (JavaScript, mocks only), tested by
`node tools/cm_reference/test_cm_builds.mjs`. `tools/ci_app_build.py` is the CI side:
`python3 tools/ci_app_build.py android|ios --dry-run` exports the app and prints the build command.

## What the site sends (frontend, done)
- `POST .../build` takes `{"abi": "...", "platform": "ios"}`. The `platform` field only goes out when
  it is `ios`: an Android build keeps the old body, so an older backend keeps working unchanged.
- The build response may carry `platform`; without it the build counts as Android. The app detail
  page keeps the requested platform on the project, so a finished iOS build shows
  "تحميل ملف iOS (غير موقّع)" and the Android one keeps "تحميل APK".
- If the backend ignores `platform` and answers with an Android build, the site says so
  ("السيرفر الحالي لسه مش بيدعم بناء iOS") instead of letting an APK pass for an iOS file.
- Covered by `app/test/ios_build_test.dart` (7 tests) and the `platform` case in
  `app/test/apk_abi_wire_test.dart`.
