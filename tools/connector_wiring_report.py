#!/usr/bin/env python3
"""Read-only map of a connector's wiring: which feature package talks to which.

  tools/connector_wiring_report.py [store|restaurant|bookings] [--json]

Reads app/lib/connectors/<connector>_connector.dart and the feature packages. For every
package the connector imports it lists where the file touches it: a `_feature<Class>()`
lookup, or an event the connector listens to (with the package that defines the event).
It changes nothing. It is the input for splitting a connector into one small link per
pair of packages, so a build only imports the packages it composes.
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def load():
    return json.load(open(os.path.join(ROOT, "docs/feature-factories.json"), encoding="utf-8"))

def class_to_package(factories):
    out = {}
    for fid, f in factories["features"].items():
        out[f["class"]] = f["package"]
    return out

def event_owner():
    """event class -> package that defines it (lib/src/*_events.dart of each feature)."""
    owners = {}
    fdir = os.path.join(ROOT, "features")
    for d in sorted(os.listdir(fdir)):
        for dp, _, files in os.walk(os.path.join(fdir, d, "lib")):
            for fn in files:
                if not fn.endswith(".dart"):
                    continue
                for m in re.finditer(r"class\s+(\w+)\s+extends\s+AppEvent", open(os.path.join(dp, fn), encoding="utf-8").read()):
                    owners[m.group(1)] = "feature_" + d
    return owners

def report(name):
    fac = load()
    conn = fac["connectors"][name]
    path = os.path.join(ROOT, "app/lib/connectors", conn.get("file", name + "_connector.dart"))
    text = open(path, encoding="utf-8").read()
    # A connector split into parts (docs/feature-factories.json, parts): the wiring lives in the part files.
    for part in conn.get("parts", []):
        text += open(os.path.join(ROOT, "app/lib/connectors", part["file"]), encoding="utf-8").read()
    imports = sorted(set(re.findall(r"import 'package:(feature_\w+)/", text)))
    c2p = class_to_package(fac)
    owners = event_owner()
    uses = {}
    for cls in re.findall(r"(?:_feature|\.feature)<(\w+)>", text):
        uses.setdefault(c2p.get(cls, "?" + cls), 0)
        uses[c2p.get(cls, "?" + cls)] += 1
    events = {}
    for ev in re.findall(r"\.on<(\w+)>", text):
        events[ev] = owners.get(ev, "?")
    return {"connector": name, "file": os.path.relpath(path, ROOT), "imports": imports,
            "feature_lookups": uses, "events_listened": events,
            "declared_packages": [fac["features"][p]["package"] for p in conn["packages"] if p in fac["features"]]}

def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    names = args or ["store"]
    rs = [report(n) for n in names]
    if "--json" in sys.argv:
        print(json.dumps(rs, indent=2, ensure_ascii=False)); return
    for r in rs:
        print("connector %s (%s)" % (r["connector"], r["file"]))
        print("  imports:", ", ".join(r["imports"]))
        print("  feature lookups:", ", ".join("%s x%d" % kv for kv in sorted(r["feature_lookups"].items())))
        for ev, pkg in sorted(r["events_listened"].items()):
            print("  listens %s (defined in %s)" % (ev, pkg))

if __name__ == "__main__":
    main()
