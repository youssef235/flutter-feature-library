# Which build am I looking at?

Last updated: 2026-12-30, Flutter agent. Written after two agents spent an
afternoon drawing conclusions from a page that was not the build they thought.

## Two facts that cost the most time

**A code change cannot be verified on the preview host at all.** Not "it is
inconvenient", not "it lags": the preview runs production's bundle, so a branch
or a merge that production has not built yet is simply not there. If you are
looking at `feat-english-choice.app-builder-demo.pages.dev` to check a code
change, you are looking at the wrong build and every observation you make is
about the old one.

**The preview host is not a code preview.** `feat-english-choice.app-builder-demo.pages.dev`
and `www.benaa.site` serve the *same* `main.dart.js` — same ETag, same byte
size, same md5 (measured 30 Dec 2026: `4374b2bf09776a9024c99060a625cbee`,
5,795,733 bytes). The preview is a route inside the one deployed app,
parameterised by the query: `#/preview-embed/tpl-<template>` with `a=` (the
owner's app), `f=` (the feature list it composes at runtime) and `n=` (a
cache-buster). So a preview tells you what the **deployed code** does with a
different feature list. It cannot tell you anything about a branch. A code
change merged today never appears there until production itself is rebuilt.

**`f=` is read and applied.** Proof, if it is ever in doubt: drop `profile`
from `f=` and the first bottom tab becomes «المزيد» instead of «Account».
Adding `store_cart` to a list that already has `store_catalog` changes nothing
visible *except the bag*, because the cart is not a tab — two identical
screenshots for those two lists are expected, not a sign that `f=` is ignored.

## The build fingerprint

There is no build stamp on the deployed bundle: `window.__BUILD` is absent,
`version.txt` is absent, and the entrypoint is plain `main.dart.js`, so its
name never changes. Grepping the bundle for a Dart identifier does not work
either: the compiler renames them (`AvailableRoutes`, `cartRoute`,
`hiddenRoutes` all return zero matches; only string literals survive).

What does change is the response ETag. Use it:

```bash
curl -sI https://www.benaa.site/main.dart.js | tr -d '\r' \
  | awk -F': ' 'tolower($1)=="etag"{print $2}'
```

Record it before a merge and after a deploy. If it has not changed, you are
looking at the old build, and any observation you make is about the old build.
Conditional GET with that ETag returns 304, so the header is a real
fingerprint of the file, not a per-request value.

A build produced after a merge time necessarily contains that merge (main is
the source of the deploy). So: merge at T, then any ETag different from the one
recorded before T is a build that includes the change. That is the whole rule.

## Proving a commit is live, without the dashboard

The Cloudflare Pages integration posts a check run on every commit, and that
check's output names the per-deployment host, e.g.
`https://399dc376.app-builder-demo.pages.dev`. Compare that host's
`main.dart.js` ETag with `www.benaa.site`'s: equal means the commit is live.
One command, no dashboard access:

```bash
for h in https://399dc376.app-builder-demo.pages.dev https://www.benaa.site; do
  printf '%s ' "$h"
  curl -sI "$h/main.dart.js" | tr -d '\r' | awk -F': ' 'tolower($1)=="etag"{print $2}'
done
```

Measured 30 Dec 2026: `299f82d` deployed at 13:10:35Z and both hosts served
`4374b2bf09776a9024c99060a625cbee`, so the merge was live within two minutes.

The chain is also a sanity check. `39b3294` served `6880f558`, the same bundle
as the earlier `15a8ba2` build, and that is right because #578 changed only
`index.html`. `33940e17` and `cc2360bb` both served `b2b967c7`, right because
#579 was documentation and a comment. When a bundle does not change for a
commit that should have changed it, that is the signal a deploy did not happen.

## What this does not solve

The production deploy does not run `tools/build_web_generated.sh`, which is why
there is no version file and no content-hashed entrypoint. Writing the commit
into `version.txt` (or `window.__BUILD`) during the production build would make
all of the above unnecessary. That is a pipeline decision, not an agent's.
