#!/usr/bin/env bash
# Customizes the host app for one generated app (name, package id, template).
# Usage: tools/gen_app.sh <app_id> <app_name> <template>
set -euo pipefail
APP_ID="$1"; APP_NAME="$2"; TEMPLATE="$3"
SAFE=$(echo "$APP_ID" | tr -c 'a-z0-9' '_' | sed 's/^_*//; s/_*$//' | cut -c1-24)
PKG="app.banna.gen.a${SAFE}"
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
