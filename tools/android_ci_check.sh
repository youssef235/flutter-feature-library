#!/usr/bin/env bash
# Builds ONE composed preset as a release APK on a CI machine (Codemagic M2 runner) and keeps
# the APK as an artifact. Debug-signed like every APK this project builds.
# Usage: tools/android_ci_check.sh PRESET [--dry-run]
# Needs Flutter, a JDK and the Android SDK on PATH/env (Codemagic images have them) and python3.
# --dry-run only prints the build command taken from the export's README.
set -euo pipefail
PRESET="${1:?preset: blank | store | restaurant | bookings}"
DRY="${2:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
python3 "$ROOT/tools/export_source.py" --template "$PRESET" --app-id "ci-check-$PRESET" \
  --app-name "CI Check" --out "$WORK/src.zip" >/dev/null
mkdir "$WORK/src" && (cd "$WORK/src" && unzip -q ../src.zip)
# The zip is one folder: the project root is inside it.
PROJ="$(ls -d "$WORK"/src/*/)"
CMD="$(python3 - "$PROJ/README-EXPORT.md" <<'PY'
import re, sys
t = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"flutter build apk --release.*?(?=\n\n|\Z)", t, re.S)
c = m.group(0).replace("\\\n", " ")
c = c.replace("<your backend url>", "https://example.invalid")
c = c.replace('"<app name>"', '"CI Check"').replace("<app id>", "ci-check")
print(re.sub(r"\s+", " ", c).strip())
PY
)"
echo "build command: $CMD"
[ "$DRY" = "--dry-run" ] && { echo "dry run: stopping before the build"; exit 0; }
cd "$PROJ"
flutter pub get
eval "$CMD"
APK="build/app/outputs/flutter-apk/app-release.apk"
test -f "$APK" || { echo "FAIL: $APK missing"; exit 1; }
cp "$APK" "$ROOT/android-ci-$PRESET.apk"
echo "OK: APK built ($PRESET)"; ls -la "$ROOT/android-ci-$PRESET.apk"
