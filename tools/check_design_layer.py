#!/usr/bin/env python3
"""P2-E step 8: the generated design layer and its path allow-list (docs/design-layer.json).

OS-DESIGN-AI may only read and edit files this check accepts as design files, so the
isolation is a rule, not a prompt. It fails when:
  1. a file under a design root is not matched by an allow pattern;
  2. an allow pattern points outside the design roots (the list was widened);
  3. a Dart file in the layer lacks the marker line, or imports anything but the
     allowed prefixes (app_core only with `show` of theme names) or another file inside the layer (no domain, data, backend, env);
  4. a file outside the layer carries the marker (a design file written elsewhere),
     or a directory named 'design' exists outside the roots in a scanned tree.
Usage: check_design_layer.py [root]   (default: repo root)
"""
import fnmatch, json, os, re, sys

root = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
cfg = json.load(open(os.path.join(root, "docs/design-layer.json"), encoding="utf-8"))
MARK, ROOTS, ALLOW = cfg["marker"], cfg["roots"], cfg["allow"]
errs = []

def rel(p):
    return os.path.relpath(p, root).replace(os.sep, "/")

def match(path, pat):
    # '**' = anything below; '*' stays inside one directory
    if pat.endswith("/**"):
        return path.startswith(pat[:-2])
    return fnmatch.fnmatchcase(path, pat) and path.count("/") == pat.count("/")

def walk(top):
    for d, dirs, files in os.walk(top):
        dirs[:] = [x for x in dirs if x not in (".git", "build", ".dart_tool", "node_modules")]
        for f in files:
            yield os.path.join(d, f)

for pat in ALLOW:
    if not any(pat.startswith(r + "/") for r in ROOTS) or ".." in pat or pat.startswith("/"):
        errs.append("allow pattern %r is outside the design roots %s" % (pat, ROOTS))

layer = set()
for r in ROOTS:
    top = os.path.join(root, r)
    for p in walk(top) if os.path.isdir(top) else []:
        path = rel(p)
        layer.add(path)
        if not any(match(path, a) for a in ALLOW):
            errs.append("%s is inside the design layer but not in the allow-list" % path)

IMP = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]([^;]*);""", re.M)
CORE = "package:app_core/app_core.dart"
for path in sorted(layer):
    if not path.endswith(".dart"):
        continue
    text = open(os.path.join(root, path), encoding="utf-8").read()
    if not text.startswith(MARK):
        errs.append("%s: first line must be %s" % (path, MARK))
    for t, tail in IMP.findall(text):
        if t == CORE:
            m = re.fullmatch(r"\s+show\s+([\w\s,]+)", tail)
            names = [n.strip() for n in m.group(1).split(",")] if m else []
            if names and all(n in cfg["app_core_theme_names"] for n in names):
                continue
            errs.append("%s: app_core may only be imported with show of theme names %s" % (path, cfg["app_core_theme_names"]))
            continue
        if any(t.startswith(p) for p in cfg["dart_imports"]):
            continue
        if not t.startswith("package:") and not t.startswith("dart:"):
            tgt = rel(os.path.normpath(os.path.join(os.path.dirname(os.path.join(root, path)), t)))
            if tgt in layer or any(match(tgt, a) for a in ALLOW):
                continue
        errs.append("%s imports %s: a design file may not reach outside the layer" % (path, t))

for s in cfg["scan"]:
    top = os.path.join(root, s)
    if not os.path.isdir(top):
        continue
    for d, dirs, files in os.walk(top):
        dirs[:] = [x for x in dirs if x not in (".git", "build", ".dart_tool", "node_modules")]
        if os.path.basename(d) == "design" and rel(d) not in ROOTS:
            errs.append("%s: a design directory outside the design roots" % rel(d))
        for f in files:
            path = rel(os.path.join(d, f))
            if path in layer or not f.endswith((".dart", ".json", ".yaml", ".md", ".txt")):
                continue
            with open(os.path.join(d, f), encoding="utf-8", errors="ignore") as fh:
                if fh.readline().startswith(MARK):
                    errs.append("%s carries the design marker but is outside the allow-list" % path)

if errs:
    print("DESIGN LAYER VIOLATIONS:")
    for e in errs:
        print("  " + e)
    sys.exit(1)
print("design layer OK: %d files" % len(layer))
