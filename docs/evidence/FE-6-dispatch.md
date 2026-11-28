# FE-6 dispatch: what the Owner does (no secrets anywhere)

Important: this proof APK points at the live backend, which has no app-auth yet. Do not install it and judge it. The real test is after R1. The proof is only: the workflow runs, and the printed proof block is right.

## 1. Push (PowerShell, frontend repo, branch mvp/sprint-1 only, never main)
    cd <your frontend clone>
    git status
    git push origin mvp/sprint-1
If `origin` is not set in that clone: `git remote add origin <your frontend repo URL>` first. This repo's local checkout has no remote configured.
Pushing mvp/sprint-1 does not run ci.yml (it runs on push to main only) and publishes nothing.

## 2. Dispatch (GitHub > Actions > build-apk > Run workflow, branch mvp/sprint-1)
Store proof (composed path):
| Input | Value | Source |
|---|---|---|
| build_id | fe6-proof-1 | you choose; release tag becomes apk-fe6-proof-1 |
| app_id | proof-store-1 | dummy; the build does not call the backend |
| app_name | Store Proof | you choose; becomes the Android label |
| template | store | fixed (docs/composition-supported.json) |
| features | store_catalog,store_cart,store_orders,store_payment,store_favorites,store_coupons,store_support | AppTemplate.store components in app/lib/apps_store.dart without the shared ones compose adds itself |
| primary_color / secondary_color | #8B5CF6 / empty | the store template colour in apps_store.dart |
| theme_mode | light | default |
| api_base_url | the live backend URL with /api/v1 | same value the platform build uses |
| library_ref | empty | builds the dispatched ref |

Restaurant proof (legacy path, must still succeed):
| Input | Value |
|---|---|
| build_id | fe6-proof-2 |
| app_id | proof-rest-1 |
| app_name | Restaurant Proof |
| template | restaurant |
| features | auth,catalog,cart,orders,favorites,rating,addresses,coupons,loyalty,support |
| other inputs | as above |
The features value is AppTemplate.restaurant.components in app/lib/apps_store.dart, which is the default list an app of that template starts with. The legacy path does not need an empty features field: an empty value falls back to the same template defaults (BuildConfig.enabledFeatures).

## 3. What the workflow prints itself
After the build, a step runs aapt on the APK and writes package id, application label, versionName, APK size in bytes, library sha and app id to the run's summary page and to the release notes. Package id is app.banna.gen.a<12 hex of sha256(app_id)>: stable per app. The library sha is only in versionName (1.0.0-<sha7>) and the notes. No local tools needed.

## 4. Copy back to the Architect
- run URL and conclusion (success / failure)
- the printed proof block (5-6 lines) for each run
- APK size in bytes
- if a run fails: the first 20 lines of the failing step
