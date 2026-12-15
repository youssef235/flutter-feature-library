#!/usr/bin/env bash
# Cloudflare Pages build entrypoint for the platform web bundle.
#
# The Pages project runs this instead of a bare `flutter build web`, so every
# deployment carries the commit it was built from: version.txt and
# window.__BUILD come from tools/build_web.sh, which also checks the bundle
# before anything is published.
#
# Pages settings this expects:
#   Build command     bash tools/build_web_pages.sh
#   Output directory  app/build/web
#   Environment       API_BASE_URL = the backend host (no /api/v1)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

: "${API_BASE_URL:?set API_BASE_URL in the Pages project environment: the backend host, no /api/v1}"

# Pages builds the commit it checked out. Use CF_PAGES_COMMIT_SHA when the
# checkout has no .git, and refuse to build an unstampable bundle rather than
# publish one that cannot say which commit it is.
if ! git -C "$ROOT" rev-parse --short=7 HEAD >/dev/null 2>&1; then
  : "${CF_PAGES_COMMIT_SHA:?no git checkout and no CF_PAGES_COMMIT_SHA: this build could not name its commit}"
  BUILD_SHA="$(printf '%s' "$CF_PAGES_COMMIT_SHA" | cut -c1-7)"
  export BUILD_SHA
fi

exec "$ROOT/tools/build_web.sh" "$API_BASE_URL"
