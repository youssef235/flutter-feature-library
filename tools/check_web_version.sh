#!/usr/bin/env bash
# Usage: tools/check_web_version.sh <web dir> [expected sha]
# A web bundle is publishable only if version.txt, the APP_VERSION baked into
# main.dart.js and (when given) the expected sha are all the same.
set -euo pipefail
DIR="${1:?web dir}"; WANT="${2:-}"
V="$(cat "$DIR/version.txt" 2>/dev/null || true)"
[ -n "$V" ] || { echo "no version.txt in $DIR"; exit 1; }
[ -z "$WANT" ] || [ "$V" = "$WANT" ] || { echo "version.txt=$V but expected $WANT"; exit 1; }
grep -q -- "$V" "$DIR/main.dart.js" || { echo "version.txt=$V is not the APP_VERSION inside main.dart.js (stale stamp or a build without --dart-define APP_VERSION)"; exit 1; }
echo "web version OK: $V"
