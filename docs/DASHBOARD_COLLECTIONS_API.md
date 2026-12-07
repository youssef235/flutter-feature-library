# Generic dashboard collections API (proposal for backend review)

Status: proposal, nothing built, nothing live. Goal: one dashboard shell that
shows any app's data without code per app type. Today the shell
(`app/lib/dashboard_shell.dart`) builds its menu from the app's features;
`assets/dashboard/sections.json` gives each page a `collection` name
(`products`, `categories`, `orders`, ...). The store keeps using
`/api/v1/store-admin/{appId}/...` unchanged.

## Rules
- Auth: the owner's platform token, same as store-admin. A request for an
  app the caller does not own returns 404 (not 403), so ids do not leak.
- Every call is scoped by `{appId}`. A collection exists for an app only if
  one of the app's features declares it. Unknown collection: 404.
- Responses are JSON, UTF-8. Money is integer minor units plus a currency.

## 1. Describe (what the dashboard may draw)
`GET /api/v1/dashboard/{appId}/collections`

    { "collections": [
      { "feature": "booking_calendar", "name": "bookings", "label": "الحجوزات",
        "fields": [
          {"key":"customer","label":"العميل","type":"text","list":true},
          {"key":"starts_at","label":"الميعاد","type":"datetime","list":true},
          {"key":"status","label":"الحالة","type":"enum",
           "options":["new","confirmed","done","cancelled"],"list":true,"editable":true}
        ],
        "actions": ["create","update","delete"] } ] }

Field types are the ones the feature manifests already use:
text, multiline, number, money, enum, icon, image, reference, toggle, list,
plus `datetime` (ISO-8601 text; not in a manifest yet, backend accepts it).
Value rules (backend): `money` and `number` are integers only, `toggle` is
true/false, `list` is a flat list of values, `datetime` is an ISO string.
The collection name may be sent as `name`, `id` or `collection`.
(`reference` carries `refCollection`; `enum` carries `options`.)
The describe response is built from each feature's `admin.collections[]` in
`feature.manifest.json` (id, label, titleKey, subtitleKey, creatable,
deletable, fields[{key,type,label,required,editable}]). No new manifest shape.

Optional additions per field, with defaults so existing manifests need no edit
(agreed with the Owner's side; manifests stay frozen):
- `list`: show as a table column. Default true for the first 3 fields.
- `filterable`: default true for `enum`, else false.
- `sortable`: default false.
The dashboard draws list columns, forms and filters from this alone.

Every collection names the feature that owns it (`"feature"`). Content rows are
keyed by (app, feature, collection). A collection with no `feature` gets 422.

Where the description lives: inside the app's `settings.dashboard`, not in the
blueprint (the blueprint gate rejects extra keys). Shape:

    settings.dashboard = {
      "order": [...], "hidden": [...], "labels": {...},     // already exist
      "collections": [ {"feature":"booking_calendar","name":"bookings",
                        "fields":[ ... as above ... ]} ]
    }

The backend reads `collections` and serves it back from describe.

## 2. List
`GET /api/v1/dashboard/{appId}/collections/{name}?page=0&size=20&sort=created_at,desc&q=...&status=...`

    { "items": [ {"id":"...", "customer":"...", "status":"new"} ],
      "page": 0, "size": 20, "total": 134 }

`size` max 100. Filters are only on fields the describe call marks filterable.

## 3. Create / update / delete
`POST   .../collections/{name}`        body: item fields, returns the item
`PATCH  .../collections/{name}/{id}`   body: changed fields only, returns the item
`DELETE .../collections/{name}/{id}`   204

Validation errors: 422 `{ "errors": [ {"field":"customer","message":"مطلوب"} ] }`.
Only fields marked `editable` (or all on create) are accepted; others ignored
with 422, never silently.

## 4. Separation (item 7/8)
Each app's data lives under its own `appId` (own schema or tenant column, the
backend chooses). Nothing in a response may carry another app's ids. Test:
write in app A, read in app B, expect 0 items.

## Open questions for backend
1. (Answered) Store stays on store-admin; content-admin starts with content only.
2. Do store collections stay on store-admin, or move behind this API later?
2. Where do per-app custom collections live (schema per app vs tenant column)?
3. Image upload: reuse the store-admin upload endpoint?
4. Which feature declares which fields: the feature manifest (`admin` block) is
   the source today. Backend can read the same file or we publish it at build.

## Appendix: what each feature actually has today (audit, 2026-12-07)

Nothing below is declared. `admin.status` is `not_declared` in every feature
except `store_catalog` and `store_orders`, so none of these collections is
served or editable yet. The fields are read from each feature's own entities,
so the backend has a spec to build against and the gaps are named instead of
guessed.

**`catalog`** (source: `features/catalog/lib/src/domain/entities/menu.dart`)
- `categories`: name text
- `items`: categoryId reference -> categories, name text, description
  multiline, price money, imageUrl image, iconKey icon, badge text, calories
  number, sizes list, extras list, rating number (read-only), ratingCount
  number (read-only)
- Gap: the app only reads (`catalog/menu`). No owner write path exists.

**`orders`** (source: `features/orders/lib/src/domain/entities/order.dart`)
- `orders`: number text (from `id`), status enum, total money, couponCode
  text, subtotal / discount / deliveryFee / serviceFee money (read-only)
- Gap: the entity has no customer and no placed-on date. An owner page needs
  `customer` text and `placedOn` datetime from the server.
- Gap: the app only places orders (`postJson`). Nothing reads an owner list.

**`booking_catalog`** (source: `booking_venue.dart`, `booking_venue_detail.dart`,
`booking_specialty.dart`)
- `specialties`: name text, iconKey icon, imageUrl image
- `venues`: name text, tags text, priceFrom number, iconKey icon, imageUrl image
- `services`: title text, durationMin number, priceFrom money
- Gap: read-only in the app (four `getJson` calls).

**`booking_branches`** (source: `features/booking_branches/lib/src/domain/entities/branch.dart`)
- `branches`: name text, address text, closesAt text, open toggle, mapX
  number, mapY number
- Gap: read-only in the app.

**`coupons`** (source: `features/coupons/lib/src/domain/entities/coupon.dart`)
- `coupons`: code text, title text, terms multiline, validityLabel text
- Gap: the entity carries no discount value or type, only a state
  (active / used / expired) and order counters. An owner page would have
  every field except the one the owner manages coupons for. Deferred until
  the model carries the discount.

**`store_coupons`** (source: `features/store_coupons/lib/src/domain/entities/store_coupon.dart`)
- same shape as `coupons`, plus `headline` text
- Same gap: no discount value. Deferred.

**`loyalty`** (source: `features/loyalty/lib/src/domain/entities/loyalty_account.dart`)
- `rewards`: title text, subtitle text, cost number, locked toggle
- `LoyaltyAccount` (points, tier) is customer state, not owner data, so it is
  not a collection.

## What has to exist before any of these can be declared

1. The endpoints in this document, built and live.
2. `orders`: `customer` and `placedOn` in what the backend returns.
3. `coupons` and `store_coupons`: the discount value and type in the model.
4. An owner write path per feature. The app has none for these today; its
   writes are customer actions (place an order, apply a coupon, redeem
   points).
5. `store_catalog` and `store_orders` stay on `/api/v1/store-admin/{appId}/...`
   until item 1 ships.

## Owner routes that exist today (recorded here, not in the manifests)

The feature manifest schema is closed (`additionalProperties: false`) and has no
field for a URL, so the owner routes a collection is served from are recorded
here instead of in the manifests. These are backend facts as reported by the
backend side; the dashboard reads them from this document.

**`catalog`** (restaurant menu)
- `GET/POST /api/v1/restaurant-admin/{appId}/categories`
- `GET/POST/PATCH/DELETE /api/v1/restaurant-admin/{appId}/items`

**`orders`** (restaurant orders)
- `GET /api/v1/restaurant-admin/{appId}/orders`
- `PATCH /api/v1/restaurant-admin/{appId}/orders/{orderId}/status` — accepts
  CONFIRMED, ON_THE_WAY, DELIVERED, CANCELLED with no transition map, so the
  manifest action `set_order_status` carries no `transitions`.

**`booking_catalog`** (services and specialists)
- `GET/POST/PATCH/DELETE /api/v1/booking-admin/{appId}/services`
- `GET/POST/PATCH/DELETE /api/v1/booking-admin/{appId}/specialists`

**`booking_branches`** (venues and specialties)
- `GET/POST/PATCH/DELETE /api/v1/booking-admin/{appId}/venues`
- `GET/POST/PATCH/DELETE /api/v1/booking-admin/{appId}/specialties`

`services.venueId`, `specialists.venueId` and `specialists.specialtyId` point at
a collection in another feature. A manifest reference (`refCollection`) only
resolves inside its own feature, so those three are declared `text` for now and
the dashboard resolves them against `booking_branches.venues` /
`booking_branches.specialties` when it draws the form.
