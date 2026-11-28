## Backend evidence, round 3 (branch mvp/sprint-1, HEAD at writing: fca266f). Local only, no push, no deploy.
Suite at HEAD: 393 tests, 0 failures, 0 errors.

### 1. Real `features` value in the build dispatch  [measured + src]
Test: apps/DispatchFeaturesFormatTest (commit 80b714c). It creates an app with features ["auth","store_catalog","store_cart","store_orders"], calls POST /api/v1/apps/{userId}/{appId}/build and captures the DispatchInputs sent to the GitHub client.
- features = `auth,store_catalog,store_cart,store_orders` (comma-joined, no spaces, same order the client sent)
- template = `store`, signing_url = null (so the input is not sent), api_base_url = value of app.api-base-url
- [src] AppsController.featuresOf, lines 167-181: skips blank entries, trims, returns null when the list is empty.
- [src] Dispatch input names: build_id, app_id, app_name, template, features, api_base_url (+ signing_url only when not null), ref "main" (GithubActionsHttpClient lines 43-51).
- Dependency check runs before the dispatch: store_orders without auth gives 400 FEATURE_DEPENDENCY_MISSING ("store_orders needs auth"). Any valid example must include auth and store_cart with store_orders.
- features = null (empty list): the client puts null in the dispatch inputs (JSON null). The workflow must tolerate it, or the wizard must not allow an empty list. build-apk.yml is not in the backend repo; not compared here.

### 2. T-BE8 tightening  (status: DONE-CLAIMED)
Commit: d9098c4 (base 908ea71)   Branch: mvp/sprint-1
- AT-4: asserts code = FEATURE_NOT_ENABLED as a JSON field.
- AT-1: home returns an explicit 200; customer A sees A's product in the category product list; customer B (with appId=A in query and X-App-Id header) never does.
- AT-6: reads orders[0].status = "ON_THE_WAY" and the order number from the customer's list instead of contains("way").
- AT-3: real legacy token with no typ claim (jjwt, app secret): 403 on /store/home, 200 on /profiles/{id}.
- AT-7: write check: POST /store-cart/{other}/items with another user's id = 403; the owner's own cart still 200.
- No assertion weakened or removed. Diff vs a92994e: TenantIsolationAcceptanceTest.diff.

### 3. Section 7: POSTs that return 200 (default status), same as main a92994e  [src]
No @ResponseStatus on these, identical on main: POST /apps/{userId}, /apps/{userId}/{appId}/build, /auth/login, /bookings/{userId}, /bookings/{userId}/{bookingId}/cancel, /coupons/{userId}/{code}/use, /store-coupons/{userId}/{code}/use, /loyalty/{userId}/redeem/{rewardId}, /store-cart/{userId}/items, /store-cart/{userId}/checkout, /store-cart/{userId}/coupon, /support/{userId}/messages, /addresses/{userId}/{addressId}/default, /webhooks/github.
New on this branch, 200 per Section 4: /app-auth/{appId}/login, /app-auth/{appId}/preview.
New on this branch, 201: /app-auth/{appId}/register, store-admin categories and products.
Unchanged 201 from main: /auth/register, addresses, payments methods, notifications, orders, ratings, booking-chat, booking-reviews.

### 4. T-BE6 details  (status: DONE-CLAIMED)
- ProductRequest (storeadmin/presentation/dto/ProductRequest.java): categoryId, name, brand, description, price (Double), oldPrice (Double), isNew (Boolean), sizes (List<String>), colors (List<String>), imageUrl.
- rating, ratingCount, soldCount are not request fields. If sent they are ignored and start at 0 (0.0, 0, 0) on create and update. Test: StoreAdminAcceptanceTest.ratingFieldsInTheRequestAreIgnoredAndStartAtZero.
- Goldens and their test: commit f97a9c3 (StoreAdminContractFixturesTest + 9 store-admin-*.json), not d3be083.
- BE-6 range: 83a44f6 (wip) and d3be083, diff from 2a0884a: 21 files, +949/-2, excluding the AGENT_TASKS sync commit 6356213. (The earlier 22 files +965/-17 counted that sync.) BE-7 (bbdd2e9): 9 files, +181/-2.
- docs/contracts/SHA256SUMS: 12 files, full sha256, `sha256sum -c` all OK (commit 80b714c). The 3 error-body goldens had unstable key order between runs; the fixture now writes message then code, so the shas equal the ones already sent to the frontend.
