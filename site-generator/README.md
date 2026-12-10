# Site generator

Builds one website from one site manifest. No manual step, no deploy, no database
write: the input is a manifest file, the output is a directory of static files
with `binaa-manifest.json` at its root.

The contract the manifest follows is `docs/site-manifest.md` (copied from
`app-builder-backend`, `docs/contracts/site-manifest.md`); the shape this
generator enforces is `manifests/site-manifest.schema.json`.

## Site surfaces the app does not select

The manifest decides what the site is; the worker's feature gate is only a
safety net against drift, never a feature switch. A component the app does not
select is not a page with a gate, it is not a page.

One thing sits beside that rule, and it is named in the catalogue rather than
hidden inside another page: `store_search`. The app has no search feature of
its own to select, but `GET /api/v1/store/search?q=` is an app-token route the
app itself uses, and a store with a catalogue and no way to search it is a dead
end. So `store_search` is a catalogue entry with `requires: ["store_catalog"]`,
a website surface (`/search/`), and the field lives in the site's bar. A
manifest that selects `store_catalog` without `store_search` builds a store
whose visitors cannot search it, and the build reports `/search/` as absent.

The same shape covers a component that has no website surface at all: it stays
in the catalogue with `built: false, website: false` and a recorded reason, and
the build skips it and says why instead of failing or shipping a dead page.

## What a machine needs

| | |
| --- | --- |
| Node | 20.9 or newer (built and run on 22.23.5). `package.json` carries `"engines": {"node": ">=20.9"}`. |
| Install | `npm ci` in this directory, before the first build. The generator symlinks the installed `node_modules` into the app it assembles. |
| Lockfile | `package-lock.json` is committed. Use `npm ci`; `npm install` is not needed and would rewrite the lockfile. |
| Disk | about 700 MB with `node_modules`, plus a temporary `.site-build/` of roughly 40 MB during a build, removed at the end unless `--keep-work`. |
| Network | the app's API, and only when `--catalog live` (the default). Nothing else: the fonts ship with the site, and no step reaches Google, npm or a CDN. A build with no network still succeeds and produces a working site (see "Content"). |

## The command

```
npm ci
node scripts/build-site.mjs --manifest manifests/tpl-store.json --out dist/tpl-store
```

or `npm run build:site -- --manifest <file> --out <dir>`.

| flag | default | meaning |
| --- | --- | --- |
| `--manifest <file>` | required | the site manifest, JSON, as the server returns it |
| `--out <dir>` | required | where the built site is written (replaced if it exists) |
| `--catalog live\|fixture\|none` | `live` | `live`: read the catalogue from the API at build time. `none`: bake no catalogue at all. `fixture`: the committed development snapshot, never for a real site. |
| `--base-path <path>` | `''` | where the site's routes sit; `''` is a site at the root |
| `--work <dir>` | `.site-build` | the staged app the generator assembles and builds |
| `--keep-work` | off | leave `.site-build/` in place for debugging |
| `--json` | off | print the run summary as JSON instead of a table |

Exit code 0 means the site was written. Any validation failure, a failed
`next build`, or a missing `out/` exits non-zero with the reason on stderr.

## What it does

1. Reads the manifest and validates it: schema version, app id, component ids
   against `manifests/site-components.json`, each component's `requires`
   satisfied, the palette's three colours, the API root.
2. Hashes the manifest the way the server does (sha256 over the JSON with keys
   sorted at every level). If the manifest carries `manifestHash`, the generator
   recomputes it and reports whether it matches; the site serves the server's value.
3. Assembles a Next app in `--work`: the shared library (`src/`), the route files
   from `site-template/app/` that the selected components own, and the manifest
   as `src/lib/site-manifest.generated.json`.
4. Runs `next build` (static export) with a single prerender worker, so a build
   never fans out a burst of API reads.
5. Writes `binaa-manifest.json` at the root of the output:
   `{"hash": "sha256:…", "builtAt": "…", "appId": "…"}`.
6. Copies the output to `--out`.

## Routes come from the manifest

`manifests/site-components.json` maps each component id to the route files it
owns. The generator copies only those, so a component the manifest does not
select leaves no route behind: no page file, no directory, a 404 from the host.

| component | routes |
| --- | --- |
| `store_catalog` | `/`, `/category/<id>/`, `/product/<id>/` |
| `store_cart` | `/cart/` (requires `store_catalog`) |
| `store_checkout` | `/checkout/` (requires `store_cart`) |

The site's own links follow the same rule: `src/lib/paths.ts` returns `null` for
a route whose component is absent, and the header, cards and cart buttons leave
that link out.

A manifest naming a component this generator cannot build fails the build,
rather than shipping a site that is quietly missing a page.

## Content

The manifest is the shape, never the content. Products, prices and the cart come
from the app's API at runtime, through the site's own `/api` proxy
(`public/_worker.js`), which holds the app token server-side.

- `--catalog live` (default): the API is read once at build time, one category at
  a time, so pages paint with real content and no spinner. Every page then
  re-reads its data in the browser.
- `--catalog none`: nothing is baked. The home page fills itself in the browser,
  and product and category pages are served by `/product/view/` and
  `/category/view/`, which read the id from the address and ask the API. A
  product added after a build works without a rebuild.
- `--catalog fixture`: the committed snapshot in `src/data/`. Development only.

With `live` and the API unreachable, the build succeeds with no baked catalogue
and behaves like `none`.

## Theme and palette

- Components and palette are read at build time: changing them needs a rebuild.
- The theme is read at runtime: `useRuntimePalette` reads
  `GET /api/v1/app-config/{appId}` once per visit, so a colour change shows with
  no rebuild. The built colours paint first; a failed read leaves them in place.

## Environment variables

The generator sets these for the build it runs; a caller does not have to.

| variable | set by | value |
| --- | --- | --- |
| `BANNA_APP_ID` | generator | the manifest's `appId` |
| `BANNA_API_BASE_URL` | generator | the manifest's `api.baseUrl` |
| `BANNA_CATALOG` | generator | `--catalog` (`live`, `fixture`, `none`) |
| `NEXT_TELEMETRY_DISABLED` | generator | `1` |

Read but not set by the generator:

| variable | effect |
| --- | --- |
| `BANNA_PALETTE_ID` | only for a site whose manifest carries no palette colours: names a shipped palette (`mono`, `olive`, `navy`). A manifest with a palette ignores it. |

Inherited variables pass through to `next build` unchanged.

## Deploying the output (not part of the build)

`--out` is a static directory with a Pages Function (`_worker.js`) at its root.
For Cloudflare Pages, from this directory:

```
CLOUDFLARE_API_TOKEN=… CLOUDFLARE_ACCOUNT_ID=… \
  npx wrangler@3 pages deploy dist/tpl-store --project-name <project> --branch main
```

## Layout

```
scripts/build-site.mjs                the generator
site-template/app/                    the route files, one set per component
manifests/site-components.json        component id -> route files (this generator's catalog)
manifests/site-manifest.schema.json   the manifest shape
manifests/*.json                      example manifests (the QA app, and one with a component removed)
src/                                  the shared library the routes import
public/_worker.js                     the site's API proxy and runtime-page fallback
public/fonts/                         the four faces, served by the site
docs/site-manifest.md                 the platform contract this reads
```
