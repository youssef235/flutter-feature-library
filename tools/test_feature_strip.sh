#!/usr/bin/env bash
# Feature composition gate: an export carries only the features the user
# picked (plus what they require). Not picked means no package folder, no
# pubspec line and no `package:feature_*` import anywhere in the export.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
bad=0
check() { # name template features expected-packages(comma, sorted)
  python3 "$here/tools/export_source.py" --template "$2" --app-id demo-1 --app-name Demo --features "$3" --out "$tmp/$1.zip" >/dev/null || { echo "FAIL $1: export"; bad=1; return; }
  python3 - "$tmp/$1.zip" "$4" "$1" <<'PY' || bad=1
import re, sys, zipfile
z = zipfile.ZipFile(sys.argv[1]); want = set(filter(None, sys.argv[2].split(","))); name = sys.argv[3]
dirs = {n.split("/")[1] for n in z.namelist() if n.startswith("features/") and n.count("/") >= 2}
if dirs != want: print("FAIL %s: features/ has %s, wanted %s" % (name, sorted(dirs), sorted(want))); sys.exit(1)
used = set()
for n in z.namelist():
    if n.endswith(".dart") and n.startswith("app/"):
        used |= set(re.findall(r"package:feature_([a-z_]+)/", z.read(n).decode("utf-8", "ignore")))
if not used <= want: print("FAIL %s: app code imports unpicked %s" % (name, sorted(used - want))); sys.exit(1)
pub = z.read("app/pubspec.yaml").decode()
decl = set(re.findall(r"^\s+feature_([a-z_]+):", pub, re.M))
if decl != want: print("FAIL %s: pubspec declares %s" % (name, sorted(decl))); sys.exit(1)
PY
}
check store-core store auth,store_catalog,profile auth,profile,store_catalog
check store-nolook store auth,store_catalog auth,store_catalog
check store-looks store auth,store_catalog,settings,theme_mode,notifications auth,notifications,settings,store_catalog,theme_mode
if [ "${1:-}" = "--all" ]; then python3 "$here/tools/strip_sweep.py" || bad=1; fi
if [ $bad -ne 0 ]; then exit 1; fi
echo "feature strip OK: 3 exports carry only the picked features"
