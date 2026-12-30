#!/usr/bin/env bash
# Builds the platform web bundle for publishing.
# Usage: tools/build_web.sh https://backend-host   (host only, no /api/v1)
set -euo pipefail
HOST="${1:?backend host, e.g. https://example.com}"
case "$HOST" in
  *"/api/v1"*) echo "API_BASE_URL must be the host only (the client adds /api/v1)"; exit 1;;
esac
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# The stamp is the sha of THIS checkout (not of whatever directory the caller is in),
# and a dirty tree cannot be stamped as a commit.
# BUILD_SHA lets a host that builds without a .git directory (Cloudflare
# Pages) pass the commit it is building; everything else stamps its own HEAD.
SHA="${BUILD_SHA:-}"
if [ -z "$SHA" ]; then
  SHA="$(git -C "$ROOT" rev-parse --short=7 HEAD)"
  if [ -z "${BUILD_ALLOW_DIRTY:-}" ] && [ -n "$(git -C "$ROOT" status --porcelain --untracked-files=no)" ]; then
    echo "tracked files changed: commit first, so the version stamp is true (or BUILD_ALLOW_DIRTY=1 for a throwaway build)"; exit 1
  fi
fi
cd "$ROOT/app"
rm -rf build/web
# --no-web-resources-cdn is kept but does NOT take effect: the served
# buildConfig carries no useLocalCanvasKit, and flutter.js falls back to
# https://www.gstatic.com/flutter-canvaskit/<engineRevision>/chromium/, which
# is what a browser actually loads (measured 22 Dec 2026). The CDN's chromium
# variant is 1.56 MB against the 2.91 MB copy in build/web/canvaskit, so the
# fallback is the better one for the customer - but it is a CDN we do not
# control, and it is on the critical path in Egypt. The local canvaskit files
# stay published as a fallback for the day a build does honour the flag.
# --web-content-hash puts the content hash in the entrypoint's name
# (main.dart.<hash>.js), and `_headers` answers /main.dart.*.js `immutable` for
# a year on that basis.
#
# MEASURED 30 Dec 2026: production does not get this. The live site serves
# /main.dart.js with `max-age=0, must-revalidate`, has no version.txt, no
# precache_manifest.json and no window.__BUILD, and the bundle carries no
# APP_VERSION sha - which means the Cloudflare Pages build is not running this
# script at all. See docs/web-production-build-contract.md for the table and the
# one-pass check. Do not read the flags below as a description of the live site;
# they are what this script would produce if it were the Pages build command.
#
# With the unhashed name every visit revalidates the bundle. Measured the same
# day on one warm profile with no deploy between: first load 1,606,528 bytes
# transferred for main.dart.js (5,795,174 decoded), next load 300 bytes with the
# same decoded size - a 304, no body. The repeat-visit cost is the round trip,
# not the download.
flutter build web --release --no-wasm-dry-run --no-web-resources-cdn --web-content-hash --base-href / \
  --dart-define API_BASE_URL="${HOST%/}" --dart-define APP_VERSION="$SHA"
"$ROOT/tools/strip_web_build.sh" build/web
printf '%s' "$SHA" > build/web/version.txt
# The real-device timing beacon reports which build produced a number.
sed -i "s|</head>|  <script>window.__BUILD='$SHA'</script>\n</head>|" build/web/index.html
"$ROOT/tools/check_web_version.sh" build/web "$SHA" "${HOST%/}"
if grep -q "api/v1/api/v1" build/web/main.dart.js; then echo "doubled path"; exit 1; fi
echo "built $SHA"
