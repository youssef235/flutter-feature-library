# Separate web dashboard (PROPOSAL, nothing built, no cost committed)

Owner decision relayed 2026-12-04 01:17: the dashboard is a separate web app, not a screen inside the platform.
A customer can later take it and host it on their own domain, or leave it with us on a paid domain subscription.
Hosting and subscription cost money: this document commits to none of it.

## What exists today (from the code)
- Only 2 of 30 manifests declare an `admin` block (store_catalog, store_orders); 28 say `not_declared`.
- `features/admin` has a generic collection admin (list, form, image upload) that is not mounted anywhere,
  and a store admin screen that is mounted inside the platform for store apps only.
- The Phase 2 rows that cover this (P2-F generic admin, P2-N dashboard composer, P2-O hosting and delivery bundle) are NOT OPENED.

## Proposed design
1. **One Flutter web target, `dashboard/`**, built from the same repo. It knows nothing about a specific app type:
   it reads a generated `dashboard.config.json` and renders collections (list, form with image upload, status actions),
   statistics, and navigation from it. It reuses `features/admin`.
2. **Generation**: `tools/compose_dashboard.py <app blueprint>` merges the `admin` blocks of the features the app
   contains (store: categories, products, orders, coupons; restaurant: menu categories, dishes, orders, ...) into
   `dashboard.config.json`, plus the app's API base URL and appId. Features without an `admin` block get no pages.
   This needs the missing `admin` blocks declared per feature (the real work: 28 manifests) and each backend admin route.
3. **Opening it from the platform**: the app page gets "لوحة التحكم" which opens `https://<dashboard-host>/#/<appId>`
   in a new tab. The platform passes nothing secret in the URL; the dashboard asks for login.
4. **Login**: owner uses the platform account; a manager uses the app_managers account (MANAGER token, already accepted by
   `/store-admin/**`). A manager login screen is new frontend work, and the backend needs `/admin/**` routes for all app types.
5. **Export and independent hosting**: `dashboard/` builds to static files (`flutter build web`) with the API base baked in
   via dart-define, same as `tools/build_web.sh`. The delivery bundle (P2-O) would include that zip, so the customer can upload it
   to any static host on their own domain. Hosted with us, it is one static site per customer (or one shared site that routes by appId).
6. **Honest limits**: the dashboard can only control what the backend exposes. Today that is store only. Restaurant, bookings
   and blank need new backend admin routes, which need the Owner's approval and the Architect's authorization before any push.

## Order of work (each step one commit, tested)
A. Restaurant UI finish (current). B. Image upload (done for store). C. `dashboard/` shell reading a hand-written config for
the store (proves the shell, reuses the store admin). D. Declare admin blocks for restaurant and bookings and add the
backend contract drafts. E. `compose_dashboard` generator and a per-app-type test of every dashboard action. F. Manager login.
G. Export in the delivery bundle. Domain and hosting subscription: not started, needs the Owner's decision on price and provider.
