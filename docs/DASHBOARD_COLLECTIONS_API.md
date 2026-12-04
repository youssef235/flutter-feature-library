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
