#!/usr/bin/env bash
# Customizes the host app for one generated app (name, package id, template).
# Usage: tools/gen_app.sh <app_id> <app_name> <preset id | @blueprint.json> [package id]
# The preset must exist in docs/presets (tools/preset_info.py); an unknown one stops the build.
# The package id depends on the app id only (short hash), so a rebuild of the
# same app installs as an update. The library sha lives in the release notes
# and in versionName, never in the package id.
set -euo pipefail
APP_ID="$1"; APP_NAME="$2"; TEMPLATE="$3"
# Composed templates (docs/composition-supported.json): id = a + 12 hex of
# sha256(app id). Legacy templates, and any template listed in
# docs/legacy-package-id.json (restaurant: composed, but already installed under
# the original scheme), keep the original id scheme so installed apps keep updating.
INFO="$(dirname "$0")/preset_info.py"
# python3 on Linux/macOS, python (or py) in Git Bash on Windows; pick one that really runs.
PYTHON=""
for c in python3 python py; do if command -v "$c" >/dev/null 2>&1 && "$c" -c "import sys" >/dev/null 2>&1; then PYTHON="$c"; break; fi; done
[ -n "$PYTHON" ] || { echo "python not found" >&2; exit 1; }
TEMPLATE="$("$PYTHON" "$INFO" template "$TEMPLATE")"
# The package id is the app's own, never the platform's: derived from the app's
# name (or its id when the name has no latin letters), with no default that
# carries a platform name. An app that cannot be named stops the build.
# The app owner names the package id in the blueprint (settings.packageId); it
# is the id a customer sees in their store listing and in their source. Only
# when the blueprint carries none is one derived here.
APP_PKG="${4:-}"
PKG=""
if [ -n "$APP_PKG" ]; then
  printf '%s' "$APP_PKG" | grep -Eq '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$' \
    || { echo "packageId ${APP_PKG} is not a valid package id (two or more lowercase segments, each starting with a letter)" >&2; exit 1; }
  case "$APP_PKG" in
    *banna*) echo "packageId ${APP_PKG} carries the platform name" >&2; exit 1 ;;
  esac
  PKG="$APP_PKG"
fi
SLUG=$(printf '%s' "${APP_NAME:-}" | tr -c 'a-zA-Z0-9' '_' | sed 's/__*/_/g; s/^_*//; s/_*$//' | tr 'A-Z' 'a-z' | cut -c1-24)
[ -n "$SLUG" ] || SLUG=$(printf '%s' "${APP_ID:-}" | tr -c 'a-zA-Z0-9' '_' | sed 's/__*/_/g; s/^_*//; s/_*$//' | tr 'A-Z' 'a-z' | cut -c1-24)
[ -n "$SLUG" ] || { echo "no package id: an app needs a name or an id" >&2; exit 1; }
# A package segment is [a-z][a-z0-9_]*: it may not start with a digit. A hyphen here used
# to reach build.gradle.kts ("app.my-shop.a1b2") and stop the export where the build reads
# the applicationId, so every non-alphanumeric becomes an underscore and repeats collapse.
case "$SLUG" in [a-z]*) : ;; *) SLUG="a$SLUG" ;; esac
if [ -z "$PKG" ] && "$PYTHON" "$INFO" composed "$TEMPLATE" && ! "$PYTHON" "$INFO" legacy-package-id "$TEMPLATE"; then
  # Canonical form: the app id alone, never the name. A rename must not ship as a
  # different app, and the id carries no platform branding.
  HASH=$(printf '%s' "$APP_ID" | sha256sum | cut -c1-16)
  PKG="app.a${HASH}"
elif [ -z "$PKG" ]; then
  SAFE=$(echo "$APP_ID" | tr -c 'a-z0-9' '_' | sed 's/__*/_/g; s/^_*//; s/_*$//' | cut -c1-24)
  [ -n "$SAFE" ] || SAFE="app"
  case "$SAFE" in [a-z]*) : ;; *) SAFE="a$SAFE" ;; esac
  PKG="app.${SLUG}.a${SAFE}"
fi
# Whatever path produced it, an invalid id stops the build here instead of reaching
# gradle and failing there with a message about a different file.
printf '%s' "$PKG" | grep -Eq '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$' \
  || { echo "package id ${PKG} is not valid: segments start with a letter and hold only letters, digits and underscores" >&2; exit 1; }
GRADLE=app/android/app/build.gradle.kts
MANIFEST=app/android/app/src/main/AndroidManifest.xml
# The app's gradle may pin the id as a literal or read it from
# gradle.properties (bannaApplicationId); both forms become this app's own id.
# A shape this does not match stops the build instead of shipping every app
# with the shared default package.
sed -i.bak -E "s/^([[:space:]]*applicationId[[:space:]]*=[[:space:]]*).*/\1\"${PKG}\"/" "$GRADLE" && rm -f "$GRADLE.bak"
if ! grep -q "applicationId = \"${PKG}\"" "$GRADLE"; then
  echo "applicationId was not rewritten in $GRADLE" >&2
  exit 1
fi
"$PYTHON" - "$MANIFEST" "$APP_NAME" <<'PY'
import re,sys
p,name=sys.argv[1],sys.argv[2]
s=open(p,encoding='utf-8').read()
name=name.replace('&','&amp;').replace('"','&quot;').replace('<','&lt;')
s=re.sub(r'android:label="[^"]*"','android:label="%s"'%name,s,count=1)
open(p,'w',encoding='utf-8').write(s)
PY
# The web shell is the app's too: its title, its home-screen name and its
# manifest carried the builder's name, which a customer app must never wear.
"$PYTHON" - "app/web/index.html" "app/web/manifest.json" "$APP_NAME" <<'PY'
import json, re, sys
index, manifest, name = sys.argv[1], sys.argv[2], sys.argv[3]
t = open(index, encoding="utf-8").read()
t = re.sub(r"<title>[^<]*</title>", "<title>%s</title>" % name, t, count=1)
t = re.sub(r'(name="apple-mobile-web-app-title" content=")[^"]*(")', lambda m: m.group(1) + name + m.group(2), t, count=1)
t = re.sub(r'(name="description" content=")[^"]*(")', lambda m: m.group(1) + name + m.group(2), t, count=1)
open(index, "w", encoding="utf-8").write(t)
m = json.load(open(manifest, encoding="utf-8"))
m["name"] = name
m["short_name"] = name
open(manifest, "w", encoding="utf-8").write(json.dumps(m, ensure_ascii=False, indent=4) + "\n")
PY

echo "package=${PKG}"
