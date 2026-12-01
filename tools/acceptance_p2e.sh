#!/usr/bin/env bash
# P2-E acceptance run (local). Usage: tools/acceptance_p2e.sh [--full]
#   always: generated files current, template-branch gate, composition status of every preset
#   --full: store source export twice (identical bytes), unzip, pub get, analyze, web build
# The status of each preset is computed from the data, not written by hand.
set -u
cd "$(dirname "$0")/.."
bad=0
python3 tools/gen_presets.py --check || bad=1
python3 tools/check_template_branches.py || bad=1
python3 - <<'PY'
import json, os, subprocess, sys
fac = json.load(open("docs/feature-factories.json"))["features"]
comp = json.load(open("docs/composition-supported.json"))
for f in sorted(os.listdir("docs/presets")):
    if not f.endswith(".json"): continue
    p = json.load(open("docs/presets/" + f))
    missing = [c for c in p["components"] if c not in fac]
    state = "COMPOSED" if p["id"] in comp else "legacy path"
    note = "" if not missing else " | cannot compose yet, no factory entry for: " + ",".join(missing)
    print("preset %-10s %-11s%s" % (p["id"], state, note))
PY
if [ "${1:-}" = "--full" ]; then
  d="$(mktemp -d)"; trap 'rm -rf "$d"' EXIT
  python3 tools/export_source.py --template store --app-id acc-1 --app-name Acc --out "$d/a.zip" || bad=1
  python3 tools/export_source.py --template store --app-id acc-1 --app-name Acc --out "$d/b.zip" || bad=1
  [ "$(sha256sum < "$d/a.zip")" = "$(sha256sum < "$d/b.zip")" ] && echo "store export: identical bytes" || { echo "store export: DIFFERENT"; bad=1; }
  (cd "$d" && mkdir x && cd x && unzip -q ../a.zip && cd app && flutter pub get >/dev/null && flutter analyze && \
    flutter build web --release -t lib/main_generated.dart --dart-define=BANNA_APP_ID=acc-1 --dart-define=API_BASE_URL=http://localhost:1 >/dev/null && echo "store export: analyze clean, web build OK") || bad=1
fi
[ $bad = 0 ] && echo "acceptance: OK" || echo "acceptance: FAILED"
exit $bad
