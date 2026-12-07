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
mkdir -p "$tmp/app/web"
printf '<title>x</title>\n<meta name="apple-mobile-web-app-title" content="x">\n<meta name="description" content="x">\n' > "$tmp/app/web/index.html"
printf '{"name":"x","short_name":"x"}\n' > "$tmp/app/web/manifest.json"
cd "$tmp"; bad=0
ck() { if [ "$2" != "$3" ]; then echo "FAIL $1: got '$2' want '$3'"; bad=1; fi; }
# the real tree reads the id from gradle.properties (bannaApplicationId) instead
# of a literal: the generator must still give each app its own package, and two
# apps must never share one.
printf 'val bannaApplicationId = (project.findProperty("bannaApplicationId") as String?) ?: "com.banna.store"\nandroid {\n    applicationId = bannaApplicationId\n}\n' > "$tmp/app/android/app/build.gradle.kts"
vpkg1="app.a$(printf '%s' proof-var-1 | sha256sum | cut -c1-16)"
vpkg2="app.a$(printf '%s' proof-var-2 | sha256sum | cut -c1-16)"
ck variable-form "$(tools/gen_app.sh proof-var-1 V store)" "package=$vpkg1"
ck variable-form-applied "$(grep -o 'applicationId = "[^"]*"' app/android/app/build.gradle.kts)" "applicationId = \"$vpkg1\""
tools/gen_app.sh proof-var-2 V store >/dev/null
ck variable-form-distinct "$(grep -o 'applicationId = "[^"]*"' app/android/app/build.gradle.kts)" "applicationId = \"$vpkg2\""
if [ "$vpkg1" = "$vpkg2" ]; then echo "FAIL two apps share one applicationId"; bad=1; fi
# a gradle that does not have the anchor at all stops the build instead of
# shipping the shared default package
echo 'android { }' > "$tmp/app/android/app/build.gradle.kts"
tools/gen_app.sh proof-var-3 V store >/dev/null 2>&1; ck variable-form-missing-anchor $? 1
# put the literal fixture back: the preset cases below build on it
echo 'applicationId = "x"' > "$tmp/app/android/app/build.gradle.kts"
# a preset id still works, and keeps the legacy / composed package id schemes
ck legacy "$(tools/gen_app.sh proof-rest-1 R restaurant)" "package=app.r.aproof_rest_1"
ck composed "$(tools/gen_app.sh proof-store-1 S store)" "package=app.a$(printf '%s' proof-store-1 | sha256sum | cut -c1-16)"
# Canonical id: the app id alone. Two different names for one app give one id, and the
# id is a valid package id that the build's Firebase gate can match.
ck name-irrelevant-a "$(tools/gen_app.sh proof-two-1 "My Shop" store)" "package=app.a$(printf '%s' proof-two-1 | sha256sum | cut -c1-16)"
ck name-irrelevant-b "$(tools/gen_app.sh proof-two-1 "24 Hours" store)" "package=app.a$(printf '%s' proof-two-1 | sha256sum | cut -c1-16)"
ck canonical-valid "$(grep -o 'applicationId = "[^"]*"' app/android/app/build.gradle.kts | grep -cE '^applicationId = "app\.a[0-9a-f]{16}"$')" 1
# An id the platform passed is authoritative: nothing derived replaces it.
ck explicit-wins "$(tools/gen_app.sh proof-two-2 "My Shop" store app.a0123456789abcdef)" "package=app.a0123456789abcdef"
ck explicit-applied "$(grep -o 'applicationId = "[^"]*"' app/android/app/build.gradle.kts)" 'applicationId = "app.a0123456789abcdef"'
echo '{"template":"restaurant"}' > flat.json
# restaurant is composed but keeps the legacy id (installed apps must update, not duplicate)
python3 tools/preset_info.py composed restaurant; ck restaurant-composed $? 0
python3 tools/preset_info.py legacy-package-id restaurant; ck restaurant-legacy-scheme $? 0
python3 tools/preset_info.py legacy-package-id store; ck store-not-legacy-scheme $? 1
ck restaurant-id-unchanged "$(tools/gen_app.sh proof-rest-2 R @flat.json 2>/dev/null)" "package=app.r.aproof_rest_2"
# an unknown preset stops the build
tools/gen_app.sh x X nope >/dev/null 2>&1; ck unknown $? 2
# blueprints: the shape the app sends today, and a flat one
echo '{"name":"A","settings":{"template":"store","features":["auth","store_catalog"]}}' > bp.json
ck bp-template "$(python3 tools/preset_info.py template @bp.json)" store
ck bp-features "$(python3 tools/preset_info.py features @bp.json)" auth,store_catalog
ck flat-features "$(python3 tools/preset_info.py features @flat.json)" "$(python3 -c "import json;print(','.join(json.load(open('docs/presets/restaurant.json'))['components']))")"
ck bp-gen "$(tools/gen_app.sh a1 A @bp.json)" "package=app.a$(printf '%s' a1 | sha256sum | cut -c1-16)"
# a preset added as data only is accepted, not composed
sed 's/"id": "blank"/"id": "cafe"/' docs/presets/blank.json > docs/presets/cafe.json
ck new-preset "$(python3 tools/preset_info.py template cafe)" cafe
python3 tools/preset_info.py composed cafe; ck new-legacy $? 1
echo '{"settings":{"template":"nope"}}' > bad.json
python3 tools/preset_info.py template @bad.json >/dev/null 2>&1; ck bad-bp $? 2
[ $bad = 0 ] && echo "gen scripts OK"
exit $bad
