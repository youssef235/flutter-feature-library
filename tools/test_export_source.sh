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
m() { unzip -p "$1" '*/build-metadata.json' | python3 -c "import json,sys;d=json.load(sys.stdin);print(d['$2'])"; }
ck same-input-sha "$(m a.zip input_sha256)" "$(m b.zip input_sha256)"
ck same-source-sha "$(m a.zip source_sha256)" "$(m b.zip source_sha256)"
ne other-input-sha "$(m a.zip input_sha256)" "$(m c.zip input_sha256)"
ck library-sha "$(m a.zip library_sha)" "$(git -C "$here" rev-parse HEAD)"
ck catalog-sha "$(m a.zip catalog_sha)" "$(head -1 "$here/docs/contracts/real-catalog.sha")"
# source_sha256 really is the hash of the files in the zip (not a claim)
python3 - a.zip <<'PY' || bad=1
import hashlib, json, sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
raw = z.namelist()
roots = {n.split("/", 1)[0] for n in raw}
# One folder at the top, and nothing loose beside it.
if len(roots) != 1 or not all("/" in n for n in raw):
    print("FAIL the zip is not one folder:", sorted(roots)[:5]); sys.exit(1)
pre = roots.pop() + "/"
if pre == "/": print("FAIL empty folder name"); sys.exit(1)
names_all = [n[len(pre):] for n in raw]
h = hashlib.sha256()
for n in sorted(x for x in names_all if x != "build-metadata.json"):
    h.update(n.encode() + b"\0" + hashlib.sha256(z.read(pre + n)).hexdigest().encode() + b"\n")
want = json.loads(z.read(pre + "build-metadata.json"))["source_sha256"]
if h.hexdigest() != want: print("FAIL source_sha256 does not match the zip files"); sys.exit(1)
names = set(names_all)
pub = z.read(pre + "pubspec.yaml").decode()
if "flutter_svg" in pub or "feature_art" in pub or any(n.startswith("assets/feature_art") for n in names):
    print("FAIL platform card art (flutter_svg / feature_art) leaked into the export"); sys.exit(1)
for need in ("blueprint.json", "README-EXPORT.md", "lib/main_generated.dart", "lib/host/generated_app.dart", "lib/host/generated_config.dart", "lib/design/theme/design_theme.dart", "packages/core/pubspec.yaml", "packages/features/store_catalog/pubspec.yaml"):
    if need not in names: print("FAIL missing", need); sys.exit(1)
for no in ("lib/main.dart", "lib/apps_store.dart", "pubspec.lock", "app/pubspec.yaml", ".wrangler/cache/pages.json"):
    if no in names: print("FAIL builder file in export:", no); sys.exit(1)
PY
python3 "$here/tools/export_source.py" --template blank --app-id d --app-name D --out r.zip >/dev/null 2>&1; ck non-composed-refused $? 1
# The entry point's own contract: with the file that declares GeneratedApp gone,
# the export has to say so instead of shipping a tree that dies in the Dart compile.
python3 - "$here" <<'PY' || bad=1
import os, shutil, sys, tempfile
sys.path.insert(0, os.path.join(sys.argv[1], "tools"))
import export_source as e
d = tempfile.mkdtemp()
lib = os.path.join(d, "lib")
os.makedirs(os.path.join(lib, "host"))
shutil.copyfile(os.path.join(sys.argv[1], "app/lib/main_generated.dart"), os.path.join(lib, "main_generated.dart"))
probs = e.entry_problems(lib)
if not any("host/generated_app.dart" in p for p in probs):
    print("FAIL the entry guard missed a missing host/generated_app.dart:", probs); sys.exit(1)
if not any("imported by main_generated.dart" in p for p in probs):
    print("FAIL the entry guard missed the dangling imports:", probs); sys.exit(1)
shutil.rmtree(d)
PY
# restaurant is composed: it exports, and keeps the legacy package id
ex restaurant Rest rr.zip; ck restaurant-exports $? 0
ex restaurant Rest rr2.zip; ck restaurant-same-bytes "$(sha256sum < rr.zip)" "$(sha256sum < rr2.zip)"
ck restaurant-legacy-pkg "$(m rr.zip package_id)" app.rest.ademo_1
# a template with the features of another template is refused, nothing written
python3 "$here/tools/export_source.py" --template restaurant --features store_catalog --app-id d --app-name D --out mm.zip >/dev/null 2>&1; ck mismatch-refused $? 1
[ ! -e mm.zip ]; ck mismatch-writes-nothing $? 0
python3 "$here/tools/export_source.py" --template nope --app-id d --app-name D --out n.zip >/dev/null 2>&1; ck unknown-preset-refused $? 1
[ $bad = 0 ] && echo "export source tests OK"
exit $bad
