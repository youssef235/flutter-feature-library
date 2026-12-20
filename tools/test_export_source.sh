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
# The library's google-services.json is another app's: a local build would fail
# with no client for this package id, so the export ships none and says where
# the app's own file goes.
for gs in (n for n in names if n.endswith("google-services.json")):
    print("FAIL the export carries a google-services.json:", gs); sys.exit(1)
readme = z.read(pre + "README-EXPORT.md").decode()
if "android/app/google-services.json" not in readme:
    print("FAIL README does not say where google-services.json goes"); sys.exit(1)
# The first file the recipient opens answers his five questions in his own
# language, not "A new Flutter project".
short = z.read(pre + "README.md").decode()
for needle in ("flutter run -t lib/main_generated.dart", "packages/features/",
               "packages/core/lib/src/theme/", "API_BASE_URL",
               "google-services.json", "lib/host/generated_app.dart"):
    if needle not in short:
        print("FAIL README.md is missing", needle); sys.exit(1)
if "A new Flutter project" in short:
    print("FAIL README.md is still the Flutter boilerplate"); sys.exit(1)
if not any("\u0600" <= c <= "\u06ff" for c in short):
    print("FAIL README.md is not in the recipient's language"); sys.exit(1)
PY
# blank is the open template: it exports, and one app may hold the features of
# two groups (a store that also takes table bookings).
python3 "$here/tools/export_source.py" --template blank --app-id d --app-name D --out r.zip >/dev/null 2>&1; ck blank-exports $? 0
python3 "$here/tools/export_source.py" --template blank --app-id mix --app-name Mix --features auth,profile,settings,notifications,store_catalog,store_cart,booking_catalog,booking_flow,my_bookings --out mix.zip >/dev/null 2>&1; ck blank-mixed-exports $? 0
python3 - mix.zip <<'PY' || bad=1
import json, sys, zipfile
z = zipfile.ZipFile(sys.argv[1]); names = z.namelist()
pre = names[0].split("/", 1)[0] + "/"
need = ["packages/features/store_catalog/pubspec.yaml", "packages/features/booking_flow/pubspec.yaml"]
missing = [n for n in need if pre + n not in names]
if missing:
    print("FAIL the mixed export is missing a feature package:", missing); sys.exit(1)
bp = json.loads(z.read(pre + "blueprint.json"))
want = ["auth", "profile", "settings", "notifications", "store_catalog", "store_cart", "booking_catalog", "booking_flow", "my_bookings"]
if sorted(bp["settings"]["features"]) != sorted(want) or bp["settings"]["template"] != "blank":
    print("FAIL the mixed blueprint:", bp["settings"]); sys.exit(1)
PY
# The app that failed on the user's machine, same preset and same seven features:
# every file its entry point imports has to be in the zip.
ex7() { python3 "$here/tools/export_source.py" --template store --app-id ea6e0efb-49f5-4016-b1a4-0389f951f0c3 --app-name "Chain Proof Store" --theme-mode light --features auth,store_catalog,store_cart,store_payment,store_orders,notifications,profile --package-id app.a2df929a4160bfee4 --primary "#1F6F4A" --out "$1"; }
ex7 ea6.zip >/dev/null || bad=1
python3 - ea6.zip <<'PY' || bad=1
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1]); names = z.namelist()
pre = names[0].split("/", 1)[0] + "/"
need = ["lib/main_generated.dart", "lib/api_base.dart", "lib/host/generated_app.dart",
        "lib/host/generated_config.dart", "lib/host/feature_hooks.g.dart",
        "lib/host/registry_env.dart", "lib/generated/registry.g.dart"]
missing = [n for n in need if pre + n not in names]
if missing:
    print("FAIL the entry point files are missing from the export:", missing); sys.exit(1)
props = z.read(pre + "android/gradle.properties").decode()
if "kotlin.compiler.execution.strategy=in-process" not in props:
    print("FAIL the exported android/gradle.properties lost the in-process Kotlin strategy"); sys.exit(1)
PY
# The prune has to hold when the root string is not the canonical form of the
# directory: on Windows it builds ".../app/lib", the walk yields ".../app/lib/host/x.dart"
# and the imports resolve to ".../app/lib/host/x.dart" with backslashes, which used to
# delete every file but the entry point. A redundant "." is the same directory, other name.
python3 - "$here" <<'PY' || bad=1
import os, shutil, sys, tempfile
sys.path.insert(0, os.path.join(sys.argv[1], "tools"))
import export_source as e
d = tempfile.mkdtemp()
lib = os.path.join(d, "app", "lib")
os.makedirs(os.path.join(lib, "host"))
open(os.path.join(lib, "main_generated.dart"), "w").write(
    "import 'host/generated_app.dart';\nimport 'api_base.dart';\nvoid main() { GeneratedApp(); }\n")
open(os.path.join(lib, "host", "generated_app.dart"), "w").write("class GeneratedApp {}\n")
open(os.path.join(lib, "api_base.dart"), "w").write("String apiBaseWithVersion(String s) => s;\n")
open(os.path.join(d, "app", "pubspec.yaml"), "w").write("dependencies:\n")
os.makedirs(os.path.join(d, "features"), exist_ok=True)
removed = e.prune(d + "/.")
if removed:
    print("FAIL prune deleted reachable files when the root is not canonical:", removed); sys.exit(1)
shutil.rmtree(d)
PY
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
