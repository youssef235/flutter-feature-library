#!/usr/bin/env bash
# Builds the platform web bundle for publishing.
# Usage: tools/build_web.sh https://backend-host   (host only, no /api/v1)
set -euo pipefail
HOST="${1:?backend host, e.g. https://example.com}"
case "$HOST" in
  *"/api/v1"*) echo "API_BASE_URL must be the host only (the client adds /api/v1)"; exit 1;;
esac
SHA="$(git rev-parse --short=7 HEAD)"
cd "$(dirname "$0")/../app"
flutter build web --release --no-wasm-dry-run --base-href / \
  --dart-define API_BASE_URL="${HOST%/}" --dart-define APP_VERSION="$SHA"
printf '%s' "$SHA" > build/web/version.txt
if grep -q "api/v1/api/v1" build/web/main.dart.js; then echo "doubled path"; exit 1; fi
echo "built $SHA"
