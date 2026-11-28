# Owner: dispatch inputs for the FE-6 store APK proof

Where: GitHub, repo Actions tab, workflow "build-apk", Run workflow, branch `mvp/sprint-1` (after you push it).
No secrets go into any input. The workflow uses the repo's own GITHUB_TOKEN for the private release.

| Input | Value | Where it comes from |
|---|---|---|
| build_id | `fe6-proof-1` (any unique string) | You choose; becomes the release tag `apk-fe6-proof-1` |
| app_id | the id of the store app you created in the platform (not one of Youssef's own apps for this proof: create a fresh store app) | Platform app page / wizard |
| app_name | e.g. `Store Proof` | You choose; becomes the Android label |
| template | `store` | Fixed. Must be in docs/composition-supported.json |
| features | `store_catalog,store_cart,store_orders,store_payment,store_favorites,store_coupons,store_support` | The component ids of that app (wizard/edit components) |
| primary_color | `#1E88E5` (optional) | App theme |
| secondary_color | `#FFB300` (optional) | App theme |
| theme_mode | `light` | App theme |
| api_base_url | the live backend base URL including `/api/v1` | Same value the platform build uses (backend deployment page) |
| library_ref | empty (builds the dispatched ref) or `mvp/sprint-1` | You choose |

Second dispatch (legacy path still works): same inputs with template `restaurant`, features empty.

Acceptance to check after the run succeeds: download `app-<app_id>.apk` from release `apk-<build_id>`; run `aapt dump badging app-<app_id>.apk | head -3` (package name must be `app.banna.gen.a<app id>s<7-char sha>`, label = app_name) and report the file size. The release notes carry the library sha.
