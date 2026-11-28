#!/usr/bin/env bash
# Customizes the host app for one generated app (name, package id, template).
# Usage: tools/gen_app.sh <app_id> <app_name> <template>
# The package id depends on the app id only (short hash), so a rebuild of the
# same app installs as an update. The library sha lives in the release notes
# and in versionName, never in the package id.
set -euo pipefail
APP_ID="$1"; APP_NAME="$2"; TEMPLATE="$3"
# Composed templates (docs/composition-supported.json): id = a + 12 hex of
# sha256(app id). Legacy templates keep the original id scheme so installed
# apps keep updating.
if python3 -c "import json,sys; sys.exit(0 if sys.argv[1] in json.load(open('docs/composition-supported.json')) else 1)" "$TEMPLATE"; then
  HASH=$(printf '%s' "$APP_ID" | sha256sum | cut -c1-12)
  PKG="app.banna.gen.a${HASH}"
else
  SAFE=$(echo "$APP_ID" | tr -c 'a-z0-9' '_' | sed 's/^_*//; s/_*$//' | cut -c1-24)
  PKG="app.banna.gen.a${SAFE}"
fi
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
