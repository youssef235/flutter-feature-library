#!/usr/bin/env bash
# Runs the walk as an integration test and keeps pictures of it.
#
# Why: a green assertion proves the app printed the right words; a picture is
# what a person can look at. The test holds on the screen that matters for a
# few seconds (WALK_HOLD), and this script screenshots the emulator while it
# does, so the picture is of the real screen, not a re-render.
#
# One line in the workflow calls this, because the emulator action runs its
# script line by line and a `cd` on its own line does not survive.
set -uo pipefail
APP_DIR="${APP_DIR:?app directory}"
OUT="${OUT:-$GITHUB_WORKSPACE/shots}"
mkdir -p "$OUT"
HOLD="${WALK_HOLD:-0}"

cd "$APP_DIR" || exit 1
flutter pub get >/dev/null 2>&1

(
  flutter test integration_test/template_walk_test.dart -d emulator-5554 \
    --dart-define=API_BASE_URL="$API_BASE_URL" \
    --dart-define=BANNA_APP_ID="$APP_ID" \
    --dart-define=BANNA_APP_NAME="$APP_NAME" \
    --dart-define=BANNA_TEMPLATE="$TEMPLATE" \
    --dart-define=BANNA_FEATURES="$FEATURES" \
    --dart-define=BANNA_PRIMARY="$PRIMARY" \
    --dart-define=BANNA_AUTH_MODE=app \
    --dart-define=WALK_EMAIL="$WALK_EMAIL" \
    --dart-define=WALK_PASSWORD="$WALK_PASSWORD" \
    --dart-define=WALK_FLOW="$TEMPLATE" \
    --dart-define=WALK_CURRENCY="$CURRENCY" \
    --dart-define=BANNA_CURRENCY="$CURRENCY" \
    --dart-define=WALK_HOLD="$HOLD" \
    > /tmp/flow.log 2>&1
  echo "EXIT=$?" >> /tmp/flow.log
) &
TEST_PID=$!

# Screenshot the emulator while the walk runs. A frame of the login screen or a
# spinner costs nothing; the ones worth keeping are the screens the test holds.
i=0
while kill -0 "$TEST_PID" 2>/dev/null; do
  i=$((i + 1))
  adb -s emulator-5554 exec-out screencap -p > "$OUT/frame-$i.png" 2>/dev/null || rm -f "$OUT/frame-$i.png"
  sleep 2
done
wait "$TEST_PID" 2>/dev/null

# Keep only the frames that are not blank: a black screen compresses to almost
# nothing and would only pad the artifact.
for f in "$OUT"/frame-*.png; do
  [ -e "$f" ] || continue
  size=$(wc -c < "$f")
  if [ "$size" -lt 20000 ]; then rm -f "$f"; fi
done
ls -la "$OUT" | tail -5
cat /tmp/flow.log
grep -q "EXIT=0" /tmp/flow.log
