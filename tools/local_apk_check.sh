#!/usr/bin/env bash
# Builds one composed APK locally (no CI) in a clean git worktree and checks it
# against the selection with tools/verify_apk_features.py.
# Usage: tools/local_apk_check.sh TEMPLATE FEATURES NAME [WORKTREE=/tmp/apkb]
# Needs JDK 17 (JAVA_HOME), the Android SDK with cmake 3.22.1 (ANDROID_HOME),
# Flutter on PATH. Gradle runs with small heap and no file watching so it fits
# a 2 GB machine. Prints RESULT: MATCH / MISMATCH, or BUILD_FAILED.
set -u
TPL="$1"; FEATS="$2"; NAME="$3"; WT="${4:-/tmp/apkb}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -d "$WT/.git" ] || [ -f "$WT/.git" ] || git -C "$ROOT" worktree add -q "$WT" HEAD
cd "$WT" || exit 2
git checkout -q -- app
cat >> app/android/gradle.properties <<'P'
org.gradle.jvmargs=-Xmx600m -XX:MaxMetaspaceSize=256m -XX:+UseSerialGC
org.gradle.workers.max=1
org.gradle.parallel=false
org.gradle.daemon=false
org.gradle.vfs.watch=false
kotlin.daemon.jvmargs=-Xmx384m
kotlin.compiler.execution.strategy=in-process
P
out=$(dart run tools/compose.dart --features "$FEATS" 2>&1) || { echo "COMPOSE_FAILED $NAME: $out" | tail -2; exit 11; }
ids=$(echo "$out" | sed 's/.*: //')
bash tools/gen_app.sh "app_chk_$NAME" "فحص $NAME" "$TPL" >/dev/null 2>&1 || { echo "GEN_FAILED $NAME"; exit 12; }
# A fresh build can be killed by the OOM killer on a 2 GB machine (Gradle plus
# the Dart AOT compiler). Gradle keeps finished tasks, so a retry continues
# where the last attempt died; up to 5 tries.
built=0
for try in 1 2 3 4 5; do
  pkill -f GradleDaemon 2>/dev/null; pkill -f gradlew 2>/dev/null
  if ( cd app && flutter pub get >/dev/null 2>&1 && flutter build apk --release -t lib/main_generated.dart \
    --target-platform android-arm64 --dart-define=BANNA_AUTH_MODE=app \
    --dart-define=API_BASE_URL=https://binaa-api-proxy.ynader2017.workers.dev \
    --dart-define=BANNA_APP_ID="app_chk_$NAME" --dart-define=BANNA_APP_NAME="فحص $NAME" \
    --dart-define=BANNA_TEMPLATE="$TPL" --dart-define=BANNA_FEATURES="$FEATS" \
    --dart-define=BANNA_THEME_MODE=light --dart-define=BANNA_PRIMARY= --dart-define=BANNA_SECONDARY= \
    >/tmp/apkchk_$NAME.log 2>&1 ); then built=$try; break; fi
done
[ "$built" -gt 0 ] || { echo "BUILD_FAILED $NAME after 5 tries (see /tmp/apkchk_$NAME.log): $(grep -m1 -A2 'went wrong' /tmp/apkchk_$NAME.log | tr '\n' ' ')"; exit 13; }
echo "built on try $built"
AAPT=$(ls "${ANDROID_HOME:-$HOME/tools/android}"/build-tools/*/aapt | sort -V | tail -1)
echo "case $NAME template=$TPL selected=[$FEATS] composed=[$ids]"
python3 tools/verify_apk_features.py app/build/app/outputs/flutter-apk/app-release.apk "$ids" --label "فحص $NAME" --aapt "$AAPT"
