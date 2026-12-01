#!/usr/bin/env bash
# P2-E step 7: gen_app.sh / preset_info.py take a preset id or a blueprint and
# reject an unknown preset. Runs in a throw-away copy; the real tree is untouched.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/tools" "$tmp/docs" "$tmp/app/android/app/src/main"
cp "$here/tools/gen_app.sh" "$here/tools/preset_info.py" "$tmp/tools/"
cp -r "$here/docs/presets" "$here/docs/composition-supported.json" "$here/docs/legacy-package-id.json" "$tmp/docs/"
echo 'applicationId = "x"' > "$tmp/app/android/app/build.gradle.kts"
echo '<application android:label="x"/>' > "$tmp/app/android/app/src/main/AndroidManifest.xml"
cd "$tmp"; bad=0
ck() { if [ "$2" != "$3" ]; then echo "FAIL $1: got '$2' want '$3'"; bad=1; fi; }
# a preset id still works, and keeps the legacy / composed package id schemes
ck legacy "$(tools/gen_app.sh proof-rest-1 R restaurant)" "package=app.banna.gen.aproof_rest_1"
ck composed "$(tools/gen_app.sh proof-store-1 S store)" "package=app.banna.gen.a$(printf '%s' proof-store-1 | sha256sum | cut -c1-12)"
echo '{"template":"restaurant"}' > flat.json
# restaurant is composed but keeps the legacy id (installed apps must update, not duplicate)
python3 tools/preset_info.py composed restaurant; ck restaurant-composed $? 0
python3 tools/preset_info.py legacy-package-id restaurant; ck restaurant-legacy-scheme $? 0
python3 tools/preset_info.py legacy-package-id store; ck store-not-legacy-scheme $? 1
ck restaurant-id-unchanged "$(tools/gen_app.sh proof-rest-2 R @flat.json 2>/dev/null)" "package=app.banna.gen.aproof_rest_2"
# an unknown preset stops the build
tools/gen_app.sh x X nope >/dev/null 2>&1; ck unknown $? 2
# blueprints: the shape the app sends today, and a flat one
echo '{"name":"A","settings":{"template":"store","features":["auth","store_catalog"]}}' > bp.json
ck bp-template "$(python3 tools/preset_info.py template @bp.json)" store
ck bp-features "$(python3 tools/preset_info.py features @bp.json)" auth,store_catalog
ck flat-features "$(python3 tools/preset_info.py features @flat.json)" "$(python3 -c "import json;print(','.join(json.load(open('docs/presets/restaurant.json'))['components']))")"
ck bp-gen "$(tools/gen_app.sh a1 A @bp.json)" "package=app.banna.gen.a$(printf '%s' a1 | sha256sum | cut -c1-12)"
# a preset added as data only is accepted, not composed
sed 's/"id": "blank"/"id": "cafe"/' docs/presets/blank.json > docs/presets/cafe.json
ck new-preset "$(python3 tools/preset_info.py template cafe)" cafe
python3 tools/preset_info.py composed cafe; ck new-legacy $? 1
echo '{"settings":{"template":"nope"}}' > bad.json
python3 tools/preset_info.py template @bad.json >/dev/null 2>&1; ck bad-bp $? 2
[ $bad = 0 ] && echo "gen scripts OK"
exit $bad
