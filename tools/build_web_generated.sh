#!/usr/bin/env bash
# Web build with the SAME dart-defines the APK pipeline bakes in, so a
# generated app can be walked through in a browser before its APK is trusted.
# Usage: tools/build_web_generated.sh <api_base_url_as_the_apk_gets_it> <app_id> <app_name> <preset id | @blueprint.json> <features_csv> [theme_mode] [primary] [secondary]
# Env: FONT, CORNER (radius), BASE_HREF (default / — set it to /path/ when the site is served under a path),
#      AUTH_MODE (default app; anything else is refused — see the guard below).
set -euo pipefail
API="${1:?api_base_url}"; APP_ID="${2:?app id}"; NAME="${3:?app name}"; TEMPLATE="${4:?template}"; FEATURES="${5:-}"
INFO="$(dirname "$0")/preset_info.py"
# A blueprint or a preset id; no features given = the blueprint's, else the preset's.
FEATURES="${FEATURES:-$(python3 "$INFO" features "$TEMPLATE")}"
TEMPLATE="$(python3 "$INFO" template "$TEMPLATE")"
MODE="${6:-light}"; PRIMARY="${7:-}"; SECONDARY="${8:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# The stamp is the sha of THIS checkout (not of whatever directory the caller is in),
# and a dirty tree cannot be stamped as a commit.
SHA="$(git -C "$ROOT" rev-parse --short=7 HEAD)"
if [ -z "${BUILD_ALLOW_DIRTY:-}" ] && [ -n "$(git -C "$ROOT" status --porcelain --untracked-files=no)" ]; then
  echo "tracked files changed: commit first, so the version stamp is true (or BUILD_ALLOW_DIRTY=1 for a throwaway build)"; exit 1
fi
# A generated app's customers belong to the app's own pool. Without this
# define the app falls back to authMode=platform and signs them into the
# platform's /api/v1/auth instead of /api/v1/app-auth/<appId> — a live site
# whose customers land in the wrong place. The APK pipeline always passes it
# (tools/ci_app_build.py, tools/local_runner, tools/local_apk_check.sh); this
# script is the one path that could forget it, so it refuses to build instead.
AUTH_MODE="${AUTH_MODE:-app}"
if [ "$AUTH_MODE" != "app" ]; then
  echo "refusing to build: AUTH_MODE must be app for a generated app (got '$AUTH_MODE'). Without BANNA_AUTH_MODE=app the app signs customers into the platform pool (/api/v1/auth) instead of its own (/api/v1/app-auth/<appId>)." >&2
  exit 1
fi
# Keep the base href a directory, whatever the caller passed: a build served
# under a path needs /path/, and an origin handed in without its slash should
# not reach --base-href that way. (Relative URLs do resolve correctly against a
# bare origin - this is hygiene, not a fix for a malformed canvaskit URL: that
# shape comes from a canvasKitBaseUrl concatenated without its trailing slash,
# and this bundle never sets one.)
BASE_HREF="${BASE_HREF:-/}"
BASE_HREF="${BASE_HREF%/}/"

cd "$ROOT/app"
rm -rf build/web
# -t lib/main_generated.dart: the app, not the dashboard that lib/main.dart
# builds in this repo. The export keeps the same entry point (CI builds it too).
# --web-content-hash: the entrypoint and the assets carry a hash of their own
# content in the filename (main.dart.<hash>.js), which is what makes `immutable`
# caching safe: a new deploy ships new names, so no browser can pin yesterday's
# engine behind today's app. It also emits precache_manifest.json, which the
# version check reads instead of guessing filenames.
flutter build web --release --no-wasm-dry-run --no-web-resources-cdn --web-content-hash -t lib/main_generated.dart \
  --base-href "$BASE_HREF" \
  --dart-define=API_BASE_URL="$API" \
  --dart-define=BANNA_AUTH_MODE="$AUTH_MODE" \
  --dart-define=BANNA_APP_ID="$APP_ID" \
  --dart-define=BANNA_APP_NAME="$NAME" \
  --dart-define=BANNA_TEMPLATE="$TEMPLATE" \
  --dart-define=BANNA_FEATURES="$FEATURES" \
  --dart-define=BANNA_THEME_MODE="$MODE" \
  --dart-define=BANNA_PRIMARY="$PRIMARY" \
  --dart-define=BANNA_SECONDARY="$SECONDARY" \
  --dart-define=BANNA_FONT="${FONT:-}" \
  --dart-define=BANNA_RADIUS="${CORNER:-}" \
  --dart-define=BANNA_FEATURE_SETTINGS="${FEATURE_SETTINGS:-}" \
  --dart-define=APP_VERSION="$SHA"
"$ROOT/tools/strip_web_build.sh" build/web
# Start the first-screen fonts downloading before the engine asks for them.
# Measured on a 1Mbps/300ms profile: first frame 37.27s -> 36.74s.
python3 "$ROOT/tools/inject_preloads.py" build/web
printf '%s' "$SHA" > build/web/version.txt
# The real-device timing beacon reports which build produced a number.
sed -i "s|</head>|  <script>window.__BUILD='$SHA'</script>\n</head>|" build/web/index.html
# --bundle-only: the generated app never reads APP_VERSION (nothing in it
# displays the version), so dart2js drops the constant and it cannot be found in
# the JS. The check then proves the directory is one intact hashed build and
# that version.txt is the commit it was built from.
"$ROOT/tools/check_web_version.sh" build/web "$SHA" "" --bundle-only
echo "built generated-app web preview at $SHA (auth mode: $AUTH_MODE)"
