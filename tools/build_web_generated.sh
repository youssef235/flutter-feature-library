#!/usr/bin/env bash
# Web build with the SAME dart-defines the APK pipeline bakes in, so a
# generated app can be walked through in a browser before its APK is trusted.
# Usage: tools/build_web_generated.sh <api_base_url_as_the_apk_gets_it> <app_id> <app_name> <preset id | @blueprint.json> <features_csv> [theme_mode] [primary] [secondary]
set -euo pipefail
API="${1:?api_base_url}"; APP_ID="${2:?app id}"; NAME="${3:?app name}"; TEMPLATE="${4:?template}"; FEATURES="${5:-}"
INFO="$(dirname "$0")/preset_info.py"
# A blueprint or a preset id; no features given = the blueprint's, else the preset's.
FEATURES="${FEATURES:-$(python3 "$INFO" features "$TEMPLATE")}"
TEMPLATE="$(python3 "$INFO" template "$TEMPLATE")"
MODE="${6:-light}"; PRIMARY="${7:-}"; SECONDARY="${8:-}"
SHA="$(git rev-parse --short=7 HEAD)"
cd "$(dirname "$0")/../app"
flutter build web --release --no-wasm-dry-run --base-href / \
  --dart-define=API_BASE_URL="$API" \
  --dart-define=BANNA_APP_ID="$APP_ID" \
  --dart-define=BANNA_APP_NAME="$NAME" \
  --dart-define=BANNA_TEMPLATE="$TEMPLATE" \
  --dart-define=BANNA_FEATURES="$FEATURES" \
  --dart-define=BANNA_THEME_MODE="$MODE" \
  --dart-define=BANNA_PRIMARY="$PRIMARY" \
  --dart-define=BANNA_SECONDARY="$SECONDARY" \
  --dart-define=APP_VERSION="$SHA"
printf '%s' "$SHA" > build/web/version.txt
echo "built generated-app web preview at $SHA"
