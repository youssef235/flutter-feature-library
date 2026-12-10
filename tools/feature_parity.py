#!/usr/bin/env python3
"""Per-feature parity for one built APK, in three columns that never merge.

    in apk    the feature's library is inside the AOT snapshot
              (package:feature_<id>/ survives in libapp.so on these builds)
    screen    a distinctive UI string from that feature's own source is inside it
    runtime   what a person saw when they used the app; "needs a device" until
              somebody writes down what they saw

A feature is never called working because its code is present. The runtime
column is filled only from --device-results, a JSON the person doing the
tap-through writes:

    {"store_cart": "ok", "store_orders": "crash when opening an order"}

Pairing is enforced with the same guard as print_apk_features.py: an APK is
only judged against the source export that produced it. A different app, or a
source zip that does not know about a feature the APK carries, is refused
rather than judged.

usage:
  tools/feature_parity.py --apk X.apk --source Y.zip [--device-results R.json]
                          [--inspect-drift] [--out FILE.md]
"""
import argparse
import json
import os
import sys
import tempfile
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import print_apk_features as pf  # noqa: E402  (shared pairing and marker logic)


def load(args):
    work = tempfile.mkdtemp()
    with zipfile.ZipFile(args.source) as z:
        z.extractall(work)
    roots = [os.path.join(work, d) for d in os.listdir(work) if os.path.isdir(os.path.join(work, d))]
    if len(roots) != 1:
        sys.exit("[parity] the source zip should hold one folder, found %d" % len(roots))
    root = roots[0]
    bp = json.load(open(os.path.join(root, "blueprint.json"), encoding="utf-8"))["settings"]
    return root, bp, bp.get("features") or []


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apk", required=True)
    ap.add_argument("--source", required=True)
    ap.add_argument("--device-results")
    ap.add_argument("--inspect-drift", action="store_true")
    ap.add_argument("--out")
    a = ap.parse_args()
    for path in (a.apk, a.source):
        if not os.path.exists(path):
            sys.exit("[parity] missing %s" % path)

    root, bp, selected = load(a)

    apk_pkg = pf.apk_package(a.apk)
    src_pkg, src_where = pf.source_package(root, bp)
    if not apk_pkg:
        sys.exit("[parity] REFUSED: no package id in the apk's manifest")
    if not src_pkg:
        sys.exit("[parity] REFUSED: the source zip carries no app id")
    if apk_pkg != src_pkg:
        sys.exit("[parity] REFUSED: apk is %s, source is %s (%s)" % (apk_pkg, src_pkg, src_where))

    blobs = pf.apk_blobs(a.apk, tempfile.mkdtemp())
    if not blobs:
        sys.exit("[parity] the apk carries no libapp.so")
    in_apk = pf.apk_feature_uris(blobs)
    picked = pf.markers(root, selected)

    extra = sorted(in_apk - set(selected))
    if extra and not a.inspect_drift:
        sys.exit("[parity] REFUSED: the apk carries %s, which this source zip does not know about; "
                 "it is a different build" % ", ".join(extra))

    device = {}
    if a.device_results:
        device = json.load(open(a.device_results, encoding="utf-8"))

    rows, missing = [], []
    for f in selected:
        code = f in in_apk
        cands = picked.get(f) or []
        marker = next((m for m in cands if any(pf.present(b, m) for _, b in blobs)), None)
        said = device.get(f)
        rows.append({
            "feature": f,
            "in_apk": "yes" if code else "NO",
            "screen": "yes" if marker else ("NO" if code else "-"),
            "runtime": said if said else "needs a device",
            "marker": marker or "",
        })
        if not code:
            missing.append(f)

    w = max([len(r["feature"]) for r in rows] + [7])
    print("[parity] apk %s  source %s  pairing %s" % (a.apk, a.source, apk_pkg))
    if extra:
        print("[parity] drift: the apk also carries %s, which this source zip does not know about" % ", ".join(extra))
    print("%-*s  %-6s  %-6s  %s" % (w, "feature", "in apk", "screen", "runtime"))
    for r in rows:
        print("%-*s  %-6s  %-6s  %s" % (w, r["feature"], r["in_apk"], r["screen"], r["runtime"]))

    unproven = [r["feature"] for r in rows if r["runtime"] == "needs a device"]
    print("[parity] %d feature(s): %d in the apk, %d with their screen, %d never run on a device"
          % (len(rows), sum(r["in_apk"] == "yes" for r in rows),
             sum(r["screen"] == "yes" for r in rows), len(unproven)))

    if a.out:
        lines = ["| feature | in APK | screen marker | runtime |", "|---|---|---|---|"]
        lines += ["| `%s` | %s | %s | %s |" % (r["feature"], r["in_apk"], r["screen"], r["runtime"]) for r in rows]
        open(a.out, "w", encoding="utf-8").write("\n".join(lines) + "\n")
        print("[parity] table written to %s" % a.out)

    if missing:
        print("[parity] FAIL: selected but not in the apk: %s" % ", ".join(missing))
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
