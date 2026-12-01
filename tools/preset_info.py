#!/usr/bin/env python3
"""Preset lookups for the build scripts (P2-E step 7). Source: docs/presets/*.json
and docs/composition-supported.json. A <template> argument is either a preset id
('store') or '@path/to/blueprint.json'. A blueprint is what the app sends today:
{"name": ..., "settings": {"template": ..., "features": [...]}} (a flat
{"template": ..., "features": [...]} is accepted too).

  preset_info.py template <template>   print the preset id (exit 2 if unknown)
  preset_info.py features <template>   print enabled features, comma separated:
                                       the blueprint's own list, else the preset's components
  preset_info.py composed <template>   exit 0 if the preset is built by composition,
                                       1 if it uses the legacy path, 2 if unknown
"""
import json, os, sys

ROOT = os.environ.get("BANNA_ROOT") or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def fail(msg, code=2):
    sys.stderr.write(msg + "\n")
    sys.exit(code)

def presets():
    out = {}
    d = os.path.join(ROOT, "docs/presets")
    for f in sorted(os.listdir(d)):
        if f.endswith(".json"):
            p = json.load(open(os.path.join(d, f), encoding="utf-8"))
            out[p["id"]] = p
    return out

def resolve(arg):
    """-> (preset id, explicit feature list)"""
    feats = []
    tid = arg
    if arg.startswith("@"):
        try:
            b = json.load(open(arg[1:], encoding="utf-8"))
        except (OSError, ValueError) as e:
            fail("blueprint %s: %s" % (arg[1:], e))
        s = b.get("settings", b) if isinstance(b, dict) else {}
        tid = s.get("template", "") if isinstance(s, dict) else ""
        f = s.get("features", []) if isinstance(s, dict) else []
        if isinstance(f, str):
            f = f.split(",")
        feats = [x.strip() for x in f if isinstance(x, str) and x.strip()]
    if tid not in presets():
        fail("unknown preset %r (known: %s)" % (tid, ", ".join(sorted(presets()))))
    return tid, feats

def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("template", "features", "composed", "legacy-package-id"):
        fail(__doc__)
    cmd, arg = sys.argv[1], sys.argv[2]
    tid, feats = resolve(arg)
    if cmd == "template":
        print(tid)
    elif cmd == "features":
        print(",".join(feats or presets()[tid]["components"]))
    elif cmd == "legacy-package-id":
        # Presets whose package id keeps the original scheme (docs/legacy-package-id.json),
        # so apps already installed keep updating. Exit 0 = legacy scheme.
        leg = json.load(open(os.path.join(ROOT, "docs/legacy-package-id.json"), encoding="utf-8"))
        sys.exit(0 if tid in leg else 1)
    else:
        comp = json.load(open(os.path.join(ROOT, "docs/composition-supported.json"), encoding="utf-8"))
        sys.exit(0 if tid in comp else 1)

main()
