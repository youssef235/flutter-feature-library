# What production actually serves (web build)

Written 30 Dec 2026 after measuring the live site, because `tools/build_web.sh`
describes a build that production does not run, and reading it is misleading.

## The contract today

www.benaa.site is served by Cloudflare Pages from the `app-builder-demo` project.
Measured on commit `cc2360bb` (30 Dec 2026, 13:20-13:25 EET):

| Marker | What `build_web.sh` would produce | What production serves |
| --- | --- | --- |
| Entrypoint name | `main.dart.<hash>.js` (`--web-content-hash`) | `main.dart.js`, unhashed |
| Bundle caching | `_headers` rule `/main.dart.*.js` -> `immutable` for a year | `cache-control: public, max-age=0, must-revalidate` |
| `version.txt` | written next to the bundle | absent: the request returns the 38 KB HTML shell (SPA fallback) |
| `precache_manifest.json` | written by the hashed build | absent: same HTML shell |
| `window.__BUILD` | injected into `index.html` | absent |
| `APP_VERSION` sha | passed as a dart-define and checked inside `main.dart.js` | absent: neither `39b3294` nor `cc2360b` appears in the 5.8 MB bundle |
| `_headers` | applied by Pages | applied: `/assets/*` answers `public, max-age=31536000, immutable` |
| `API_BASE_URL` | passed as a dart-define | baked: the bundle contains `binaa-api-proxy` and `/auth/login` |

So the Pages build is a `flutter build web` with the backend host passed as a
dart-define, plus the static `app/web/` files. It is not
`bash tools/build_web_pages.sh`. If that script ran, `version.txt` would exist,
the entrypoint would be hashed, `__BUILD` would be injected, and
`tools/check_web_version.sh` would have refused the build over the missing
`APP_VERSION` sha. Every one of those markers is missing while the two that come
from static files in `app/web/` are present.

## Why it matters

- There is no external build stamp. `window.__BUILD` is unset and
  `/version.txt` answers 200 `text/html` with the whole shell, so "which commit
  is live" cannot be answered with one request; the shell falls back to
  fingerprinting ETags.
- The entrypoint cannot be served `immutable`, because its name does not change
  between deploys. It is revalidated on every visit. Measured 30 Dec on one warm
  profile with no deploy in between: first load transferred 1,606,528 bytes for
  `main.dart.js` (5,795,174 decoded), the next load transferred 300 bytes with
  the same decoded size, i.e. a 304 and no body. The repeat-visit cost is the
  round trip, not the bytes.
- CanvasKit is not affected: it comes from gstatic
  (`cache-control: public, max-age=31536000`) and transferred 0 bytes on both
  loads.

## How to re-verify in one pass

```
curl -sI https://www.benaa.site/main.dart.js | grep -i cache-control   # expect max-age=0 today
curl -s -o /dev/null -w '%{content_type}\n' https://www.benaa.site/version.txt  # text/html = the file is absent
curl -s https://www.benaa.site/ | grep -c "__BUILD='"                  # 0 today
curl -sI https://www.benaa.site/assets/AssetManifest.bin.json | grep -i cache-control  # immutable = _headers applied
```

## If the Pages build command is ever pointed at the script

The output changes shape: a hashed entrypoint, `version.txt`,
`precache_manifest.json` and `window.__BUILD`. `_headers` already covers the
hashed names, so the caching rules start working rather than being dead. That
change belongs in the Cloudflare Pages project settings (build command
`bash tools/build_web_pages.sh`, output directory `app/build/web`, environment
`API_BASE_URL`), not in this repo, and it changes how every future deploy is
built, so it needs the owner's decision.
