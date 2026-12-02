#!/usr/bin/env bash
# Usage: tools/check_web_version.sh <web dir> [expected sha] [backend host]
# A web bundle is publishable only if version.txt, the APP_VERSION baked into
# main.dart.js and (when given) the expected sha are all the same.
set -euo pipefail
DIR="${1:?web dir}"; WANT="${2:-}"; HOST="${3:-}"
V="$(cat "$DIR/version.txt" 2>/dev/null || true)"
[ -n "$V" ] || { echo "no version.txt in $DIR"; exit 1; }
[ -z "$WANT" ] || [ "$V" = "$WANT" ] || { echo "version.txt=$V but expected $WANT"; exit 1; }
grep -q -- "$V" "$DIR/main.dart.js" || { echo "version.txt=$V is not the APP_VERSION inside main.dart.js (stale stamp or a build without --dart-define APP_VERSION)"; exit 1; }
echo "web version OK: $V"
if [ -n "$HOST" ]; then
  # The platform bundle must carry the backend host and the platform sign-in path.
  # Without API_BASE_URL the login form uses the customer-app auth (/app-auth/{appId})
  # and shows "Wrong credentials" (fee82c4 incident).
  grep -qF -- "$HOST" "$DIR/main.dart.js" || { echo "API_BASE_URL $HOST is not baked into main.dart.js"; exit 1; }
  grep -qF -- "/auth/login" "$DIR/main.dart.js" || { echo "platform sign-in path /auth/login missing from main.dart.js"; exit 1; }
  echo "web host OK: $HOST"
fi
