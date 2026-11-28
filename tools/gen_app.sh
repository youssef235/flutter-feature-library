#!/usr/bin/env bash
# Customizes the host app for one generated app (name, package id, template).
# Usage: tools/gen_app.sh <app_id> <app_name> <template>
# The package id depends on the app id only (short hash), so a rebuild of the
# same app installs as an update. The library sha lives in the release notes
# and in versionName, never in the package id.
set -euo pipefail
APP_ID="$1"; APP_NAME="$2"; TEMPLATE="$3"
HASH=$(printf '%s' "$APP_ID" | sha256sum | cut -c1-12)
PKG="app.banna.gen.a${HASH}"
GRADLE=app/android/app/build.gradle.kts
MANIFEST=app/android/app/src/main/AndroidManifest.xml
sed -i "s/applicationId = \".*\"/applicationId = \"${PKG}\"/" "$GRADLE"
python3 - "$MANIFEST" "$APP_NAME" <<'PY'
import re,sys
p,name=sys.argv[1],sys.argv[2]
s=open(p,encoding='utf-8').read()
name=name.replace('&','&amp;').replace('"','&quot;').replace('<','&lt;')
s=re.sub(r'android:label="[^"]*"','android:label="%s"'%name,s,count=1)
open(p,'w',encoding='utf-8').write(s)
PY
echo "package=${PKG}"
