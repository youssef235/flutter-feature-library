#!/usr/bin/env bash
# P2-E step 9: the source export is reproducible and honest about its inputs.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
bad=0
ck() { if [ "$2" != "$3" ]; then echo "FAIL $1: '$2' vs '$3'"; bad=1; fi; }
ne() { if [ "$2" = "$3" ]; then echo "FAIL $1: both '$2'"; bad=1; fi; }
ex() { python3 "$here/tools/export_source.py" --template "$1" --app-id demo-1 --app-name "${2:-Demo}" --out "$3" >/dev/null; }
cd "$tmp"
ex store Demo a.zip || bad=1
(cd "$tmp" && sleep 1 && ex store Demo b.zip) || bad=1
ck same-zip-bytes "$(sha256sum < a.zip)" "$(sha256sum < b.zip)"
ex store Other c.zip; ne other-name-other-zip "$(sha256sum < a.zip)" "$(sha256sum < c.zip)"
m() { unzip -p "$1" build-metadata.json | python3 -c "import json,sys;d=json.load(sys.stdin);print(d['$2'])"; }
ck same-input-sha "$(m a.zip input_sha256)" "$(m b.zip input_sha256)"
ck same-source-sha "$(m a.zip source_sha256)" "$(m b.zip source_sha256)"
ne other-input-sha "$(m a.zip input_sha256)" "$(m c.zip input_sha256)"
ck library-sha "$(m a.zip library_sha)" "$(git -C "$here" rev-parse HEAD)"
ck catalog-sha "$(m a.zip catalog_sha)" "$(head -1 "$here/docs/contracts/real-catalog.sha")"
# source_sha256 really is the hash of the files in the zip (not a claim)
python3 - a.zip <<'PY' || bad=1
import hashlib, json, sys, zipfile
z = zipfile.ZipFile(sys.argv[1]); h = hashlib.sha256()
for n in sorted(x for x in z.namelist() if x != "build-metadata.json"):
    h.update(n.encode() + b"\0" + hashlib.sha256(z.read(n)).hexdigest().encode() + b"\n")
want = json.loads(z.read("build-metadata.json"))["source_sha256"]
if h.hexdigest() != want: print("FAIL source_sha256 does not match the zip files"); sys.exit(1)
names = set(z.namelist())
pub = z.read("pubspec.yaml").decode()
if "flutter_svg" in pub or "feature_art" in pub or any(n.startswith("assets/feature_art") for n in names):
    print("FAIL platform card art (flutter_svg / feature_art) leaked into the export"); sys.exit(1)
for need in ("blueprint.json", "README-EXPORT.md", "defines.json", "lib/main_generated.dart", "lib/design/theme/design_theme.dart", "packages/core/pubspec.yaml", "packages/features/store_catalog/pubspec.yaml", "ios/Runner.xcworkspace/contents.xcworkspacedata"):
    if need not in names: print("FAIL missing", need); sys.exit(1)
for no in ("lib/main.dart", "lib/apps_store.dart", "pubspec.lock", "app/pubspec.yaml", ".wrangler/cache/pages.json"):
    if no in names: print("FAIL builder file in export:", no); sys.exit(1)
readme = z.read("README-EXPORT.md").decode()
for step in ("flutter pub get", "lib/main_generated.dart", "defines.json",
             "Runner.xcworkspace", "Product > Archive", "App Store Connect"):
    if step not in readme: print("FAIL README is missing:", step); sys.exit(1)
d = json.loads(z.read("defines.json"))
if d.get("BANNA_APP_ID") != "demo-1" or "API_BASE_URL" not in d:
    print("FAIL defines.json does not carry the app id and the api base"); sys.exit(1)
PY
# the api base is part of the export: another backend is another zip, and it
# lands in defines.json where the app reads it
python3 "$here/tools/export_source.py" --template store --app-id demo-1 --app-name Demo --out api.zip --api-base https://api.example >/dev/null || bad=1
ne api-base-changes-the-zip "$(sha256sum < a.zip)" "$(sha256sum < api.zip)"
ck api-base-in-defines "$(unzip -p api.zip defines.json | python3 -c "import json,sys;print(json.load(sys.stdin)['API_BASE_URL'])")" "https://api.example"
ck api-base-empty-by-default "$(unzip -p a.zip defines.json | python3 -c "import json,sys;print(repr(json.load(sys.stdin)['API_BASE_URL']))")" "''"
python3 "$here/tools/export_source.py" --template blank --app-id d --app-name D --out r.zip >/dev/null 2>&1; ck non-composed-refused $? 1
# restaurant is composed: it exports, and keeps the legacy package id
ex restaurant Rest rr.zip; ck restaurant-exports $? 0
ex restaurant Rest rr2.zip; ck restaurant-same-bytes "$(sha256sum < rr.zip)" "$(sha256sum < rr2.zip)"
ck restaurant-legacy-pkg "$(m rr.zip package_id)" app.banna.gen.ademo_1
# a template with the features of another template is refused, nothing written
python3 "$here/tools/export_source.py" --template restaurant --features store_catalog --app-id d --app-name D --out mm.zip >/dev/null 2>&1; ck mismatch-refused $? 1
[ ! -e mm.zip ]; ck mismatch-writes-nothing $? 0
python3 "$here/tools/export_source.py" --template nope --app-id d --app-name D --out n.zip >/dev/null 2>&1; ck unknown-preset-refused $? 1
[ $bad = 0 ] && echo "export source tests OK"
exit $bad
