# Site manifest: what a website build reads

A website for an app is built from the same record the app is built from.
One call returns everything the build needs; nothing is duplicated on the
client side, and no second copy of the component list exists anywhere.

## The call

    GET /api/v1/apps/{userId}/{appId}/site-manifest
    Authorization: Bearer <the app owner's token>

Owner only. `userId` must be the token's subject.

## The response

```json
{
  "schemaVersion": 1,
  "appId": "4e0fb89c-ea4e-4df8-9582-a15220143a6e",
  "name": "متجر",
  "template": "store",
  "components": [
    {
      "id": "store_catalog",
      "label": "Store catalog",
      "group": "store",
      "requires": [],
      "suggests": [],
      "customizable": []
    }
  ],
  "templateComponents": ["auth", "store_catalog", "store_cart", "..."],
  "theme": {
    "mode": "light",
    "primary": "#E34234",
    "secondary": "#000000",
    "surface": "#FFFFFF",
    "background": "#FFFFFF",
    "onPrimary": "#FFFFFF",
    "isDefault": true
  },
  "palette": {
    "name": "mono-vermilion",
    "background": "#FFFFFF",
    "text": "#000000",
    "accent": "#E34234",
    "source": "default"
  },
  "site": {
    "domain": "https://shop.example.com",
    "verified": true
  },
  "api": {
    "baseUrl": "https://api.example.com/api/v1",
    "appConfig": "/app-config/{appId}"
  },
  "manifestHash": "sha256:9f2c..."
}
```

- `components` are the app's selected features, each with the catalog's own
  entry (`label`, `group`, `requires`, `suggests`, `customizable`). The
  catalog is `feature-dependencies.json`, the same file the app build reads.
- `templateComponents` is the template's full preset, so a build can tell
  what else the template offers without a second call.
- `palette.source` is `default` when the app has no theme of its own (white,
  black, one vermilion accent `#E34234`) and `app` when the owner's theme
  record is in force. `theme` carries the effective values either way.
- `site.domain` is empty when no domain is registered. `site.verified` is
  true only when the owner proved the domain over DNS. When it is false the
  response carries `site.reason` in words, never a silent omission.
- **The manifest is the shape, never the content.** Products, prices, orders
  and bookings stay in the API and are read live at runtime. That is what
  keeps the manifest stable enough to hash.

## The hash

`manifestHash` is `sha256:` followed by the SHA-256 of the manifest JSON
serialized with its object keys sorted at every level (arrays keep their
order). The same app always produces the same hash; any change to a
component, a colour or the domain changes it.

The build writes the hash it built from into the artifact it deploys, and the
deployed site serves it at its own root:

    GET /binaa-manifest.json
    {"hash": "sha256:9f2c...", "builtAt": "2026-12-10T22:00:00Z",
     "appId": "4e0fb89c-ea4e-4df8-9582-a15220143a6e"}

That file is the proof: read it off a running site, then ask the server
whether it is still the app's manifest.

## Is a site still current?

    GET /api/v1/apps/{userId}/{appId}/site-manifest/verify?hash=sha256:9f2c...
    {"matches": true, "current": "sha256:9f2c..."}

`matches: false` means the app changed after that site was built.

## The rebuild rule

**المكوّنات والباليت بيتقروا وقت البناء، والثيم بيتقرأ وقت التشغيل: إضافة فيتشر أو تغيير قايمة المكوّنات مش بيظهر على الموقع غير بعد rebuild، لكن تغيير الألوان بيظهر فورًا من غير rebuild.**

Components and palette are read at build time, the theme at runtime: adding a
feature or changing the component list does not show on the site until a
rebuild, while a colour change shows at once with no rebuild.

The site reads its theme at runtime from `GET /api/v1/app-config/{appId}`,
the same call the app uses.

## Failure codes

| Situation | Status | Code |
| --- | --- | --- |
| No such app, or not the caller's | 404 | `APP_NOT_FOUND` |
| The app uses a component the catalog does not know | 500 | `SITE_MANIFEST_INCOMPLETE` |
| No such template on `GET /apps/templates/{templateId}/components` | 404 | `TEMPLATE_NOT_FOUND` |

`SITE_MANIFEST_INCOMPLETE` is deliberate: a manifest that silently dropped an
unknown component would build a site that is missing a page and look fine.
