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
flutter build web --release --no-wasm-dry-run --no-web-resources-cdn --base-href / \
  --dart-define API_BASE_URL="${HOST%/}" --dart-define APP_VERSION="$SHA"
"$ROOT/tools/strip_web_build.sh" build/web
printf '%s' "$SHA" > build/web/version.txt
# The real-device timing beacon reports which build produced a number.
sed -i "s|</head>|  <script>window.__BUILD='$SHA'</script>\n</head>|" build/web/index.html
"$ROOT/tools/check_web_version.sh" build/web "$SHA" "${HOST%/}"
if grep -q "api/v1/api/v1" build/web/main.dart.js; then echo "doubled path"; exit 1; fi
echo "built $SHA"
