#!/usr/bin/env python3
"""P2-E step 10: no code branches on a template name outside the preset data.

Scans app/lib/**/*.dart (not *.g.dart), tools/*.sh and tools/*.dart for lines that compare a
template or preset id with a literal, index a preview map by a literal, or name a template
constant. Path allow-list (docs/template-branch-allowlist.json "paths") covers feature
config and feature wiring; "lines" lists known branches that are still there, each with a
reason and the task that removes it. A new branch, or a listed one that disappears without
the list being updated, fails. Usage: check_template_branches.py [root]
"""
import json, os, re, sys

root = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
cfg = json.load(open(os.path.join(root, "docs/template-branch-allowlist.json"), encoding="utf-8"))
LIT = r"""['"]"""
PATTERNS = [
    ("id compared with a literal", re.compile(r"\b(?:t|tpl|template|preset|p)\.id\s*[!=]=\s*" + LIT)),
    ("template compared with a literal", re.compile(r"\btemplate(?:Id)?\s*[!=]=\s*" + LIT)),
    ("preview map indexed by a literal", re.compile(r"\b(?:previewTabs|appIds)\[\s*" + LIT)),
    ("template constant named", re.compile(r"\bAppTemplate\.(?:restaurant|store|bookings)\b")),
    ("map keyed by a template name", re.compile(r"^\s*" + LIT + r"(?:restaurant|store|bookings)" + LIT + r"\s*:\s")),
    ("shell branch on TEMPLATE", re.compile(r"""\$\{?TEMPLATE\}?"?\s*(?:=|==)\s*"?(?:restaurant|store|bookings|blank)\b""")),
]

def files():
    for base, exts in (("app/lib", (".dart",)), ("tools", (".sh", ".dart"))):
        top = os.path.join(root, base)
        for d, dirs, fs in os.walk(top):
            dirs[:] = [x for x in dirs if x not in ("build", ".dart_tool")]
            for f in sorted(fs):
                if f.endswith(exts) and not f.endswith(".g.dart") and not (base == "tools" and f.startswith(("test_", "check_"))):
                    yield os.path.relpath(os.path.join(d, f), root).replace(os.sep, "/")

def path_allowed(p):
    return any(p == a or (a.endswith("/*") and p.startswith(a[:-1])) for a in cfg["paths"])

found, errs = [], []
for p in files():
    if path_allowed(p):
        continue
    for n, line in enumerate(open(os.path.join(root, p), encoding="utf-8"), 1):
        s = line.strip()
        if s.startswith(("//", "#")):
            continue
        for name, pat in PATTERNS:
            if pat.search(line):
                found.append((p, s, name, n))
used = set()
for p, s, name, n in found:
    ok = next((i for i, e in enumerate(cfg["lines"]) if e["file"] == p and e["text"] == s), None)
    if ok is None:
        errs.append("%s:%d template-name branch (%s): %s" % (p, n, name, s))
    else:
        used.add(ok)
for i, e in enumerate(cfg["lines"]):
    if i not in used:
        errs.append("allow-list entry no longer matches (remove it): %s: %s" % (e["file"], e["text"]))
    if not e.get("reason") or not e.get("task"):
        errs.append("allow-list entry needs reason and task: %s" % e["file"])
if errs:
    print("TEMPLATE-NAME BRANCHES:")
    for e in errs:
        print("  " + e)
    sys.exit(1)
print("template branches OK: %d known deferred, %d allow-listed paths" % (len(cfg["lines"]), len(cfg["paths"])))
