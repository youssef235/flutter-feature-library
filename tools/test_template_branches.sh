#!/usr/bin/env bash
# P2-E step 10: the template-name gate must fail for a new branch and pass for the real tree.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
bad=0
fresh() { rm -rf "$tmp/t"; mkdir -p "$tmp/t/docs" "$tmp/t/app/lib/connectors" "$tmp/t/tools"; cp "$here/docs/template-branch-allowlist.json" "$tmp/t/docs/"
  cp -r "$here/app/lib/." "$tmp/t/app/lib/"; }
expect() { python3 "$here/tools/check_template_branches.py" "$tmp/t" >/dev/null 2>&1; got=$?; if [ "$got" != "$2" ]; then echo "FAIL $1: rc=$got want $2"; bad=1; fi; }
fresh; expect clean 0
fresh; printf "bool f(t) => t.id == 'restaurant';\n" > "$tmp/t/app/lib/new.dart"; expect id-literal 1
fresh; printf "var x = previewTabs['bookings'];\n" > "$tmp/t/app/lib/new.dart"; expect map-literal 1
fresh; printf "var x = AppTemplate.bookings;\n" > "$tmp/t/app/lib/new.dart"; expect template-constant 1
fresh; printf 'if [ "$TEMPLATE" = "restaurant" ]; then :; fi\n' > "$tmp/t/tools/x.sh"; expect shell-branch 1
fresh; printf "if (template == 'store') {}\n" > "$tmp/t/app/lib/new.dart"; expect template-literal 1
fresh; printf "const m = {\n  'store': 1,\n};\n" > "$tmp/t/app/lib/new.dart"; expect map-key-literal 1
fresh; printf "// t.id == 'store' only in a comment\n" > "$tmp/t/app/lib/new.dart"; expect comment-ok 0
fresh; printf "var a = t.id == 'store';\n" > "$tmp/t/app/lib/connectors/x.dart"; expect allowed-path 0
fresh; printf "var a = t.id == 'store';\n" > "$tmp/t/app/lib/generated.g.dart"; expect generated-skipped 0
fresh; printf "var a = Presets.byId(id);\nvar b = t.id == other.id;\n" > "$tmp/t/app/lib/new.dart"; expect data-driven-ok 0
fresh; python3 - "$tmp/t/docs/template-branch-allowlist.json" <<'PY'
import json, sys
p = sys.argv[1]
cfg = json.load(open(p, encoding="utf-8"))
cfg["lines"].append({"file": "app/lib/pages/details_page.dart",
                     "text": "if (gone) ...[",
                     "reason": "fixture", "task": "fixture"})
json.dump(cfg, open(p, "w", encoding="utf-8"), ensure_ascii=False)
PY
expect stale-allow-entry 1
fresh; sed -i 's/"task": "P2-F generic admin \/ P2-H"/"task": ""/' "$tmp/t/docs/template-branch-allowlist.json"; expect entry-without-task 1
python3 "$here/tools/check_template_branches.py" "$here" >/dev/null 2>&1 || { echo "FAIL real tree"; bad=1; }
[ $bad = 0 ] && echo "template branch gate tests OK"
exit $bad
