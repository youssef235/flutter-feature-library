#!/usr/bin/env bash
# Guards the guard: tools/build_web_generated.sh must refuse a generated web
# build whose auth mode is not `app`. Without BANNA_AUTH_MODE=app the app signs
# its customers into the platform pool (/api/v1/auth) instead of its own
# (/api/v1/app-auth/<appId>), which is a live site doing the wrong thing.
#
# The refusal has to happen BEFORE the build starts, so this test is cheap: no
# flutter, no network, no build directory touched.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT/tools/build_web_generated.sh"

out="$(AUTH_MODE=platform BUILD_ALLOW_DIRTY=1 bash "$SCRIPT" \
  https://example.invalid app-id app-name store "" 2>&1)"
code=$?

if [ "$code" -eq 0 ]; then
  echo "FAIL: build_web_generated.sh accepted AUTH_MODE=platform"
  echo "$out" | tail -5
  exit 1
fi

case "$out" in
  *BANNA_AUTH_MODE*) ;;
  *)
    echo "FAIL: the refusal did not name BANNA_AUTH_MODE"
    echo "$out" | tail -5
    exit 1
    ;;
esac

# The default has to be app, not platform: an operator who passes nothing gets
# the app pool.
grep -q 'AUTH_MODE="\${AUTH_MODE:-app}"' "$SCRIPT" || {
  echo "FAIL: the script's default auth mode is not app"
  exit 1
}
grep -q -- '--dart-define=BANNA_AUTH_MODE="\$AUTH_MODE"' "$SCRIPT" || {
  echo "FAIL: the script does not pass BANNA_AUTH_MODE to flutter"
  exit 1
}

echo "OK: generated web build defaults to the app pool and refuses anything else"

# A caller that hands in an origin without its slash must not reach --base-href
# that way: the script normalises it to a directory first.
grep -q 'BASE_HREF="\${BASE_HREF%/}/"' "$SCRIPT" || {
  echo "FAIL: the script does not normalise BASE_HREF to end with a slash"
  exit 1
}
grep -q -- '--base-href "\$BASE_HREF"' "$SCRIPT" || {
  echo "FAIL: the script does not pass the normalised BASE_HREF"
  exit 1
}

