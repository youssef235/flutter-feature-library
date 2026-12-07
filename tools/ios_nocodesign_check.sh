#!/usr/bin/env bash
# Builds ONE composed preset for iOS without code signing (proves it compiles; the result
# cannot be installed on a device or uploaded to the App Store).
# Usage: tools/ios_nocodesign_check.sh PRESET [--dry-run]
# Run on a macOS machine (Codemagic M2 runner). Needs Flutter, Xcode and python3 on PATH.
# --dry-run only prints the build command taken from the export's README (no build, any OS).
set -euo pipefail
PRESET="${1:?preset: blank | store | restaurant | bookings}"
DRY="${2:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
python3 "$ROOT/tools/export_source.py" --template "$PRESET" --app-id "ios-check-$PRESET" \
  --app-name "iOS Check" --out "$WORK/src.zip" >/dev/null
mkdir "$WORK/src" && (cd "$WORK/src" && unzip -q ../src.zip)
# The export is one project folder inside the zip, not loose files.
PROJ="$(ls -d "$WORK"/src/*/)"
# the exact build command the export documents, switched from apk to ios and unsigned
CMD="$(python3 - "$PROJ/README-EXPORT.md" <<'PY'
import re, sys
t = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"flutter build apk --release.*?(?=\n\n|\Z)", t, re.S)
c = m.group(0).replace("\\\n", " ")
c = c.replace("flutter build apk --release", "flutter build ios --release --no-codesign")
c = c.replace("<your backend url>", "https://example.invalid")
c = c.replace('"<app name>"', '"iOS Check"').replace("<app id>", "ios-check")
print(re.sub(r"\s+", " ", c).strip())
PY
)"
echo "build command: $CMD"
[ "$DRY" = "--dry-run" ] && { echo "dry run: stopping before the build"; exit 0; }
cd "$PROJ"
flutter pub get
eval "$CMD"
APP="build/ios/iphoneos/Runner.app"
test -d "$APP" || { echo "FAIL: $APP missing"; exit 1; }
echo "OK: $APP built ($PRESET), unsigned"; du -sh "$APP"
(cd build/ios/iphoneos && zip -qr "$ROOT/ios-nocodesign-$PRESET.zip" Runner.app)
ls -la "$ROOT/ios-nocodesign-$PRESET.zip"
