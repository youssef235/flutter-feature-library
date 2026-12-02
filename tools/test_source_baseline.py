#!/usr/bin/env python3
"""Baseline measurement of the source export (no behaviour change).

Known limit (owner decision 2026-12-02, recorded in docs/PHASE2_TASKS.md Section 9): the
exported source carries whole connector packages. Choosing any store feature brings all
store_* packages into the zip, so a smaller selection does not give a smaller source; the
selection shows at run time only. This test pins that fact with numbers for two selections
of the store template. When packages are split one per feature (deferred), the equality
asserts below must change on purpose.

Needs git and dart (skipped by tools/check_rules.sh without them).
"""
import json, os, re, subprocess, sys, tempfile, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SMALL = "auth,store_catalog"
FULL = "auth,store_catalog,store_cart,store_payment,store_orders,store_favorites,store_coupons,store_support"

def export(features, out):
    r = subprocess.run([sys.executable, os.path.join(ROOT, "tools/export_source.py"), "--template", "store",
                        "--app-id", "baseline", "--app-name", "Baseline", "--features", features, "--out", out],
                       cwd=ROOT, capture_output=True, text=True)
    if r.returncode != 0:
        print("FAIL export %s:\n%s%s" % (features, r.stdout, r.stderr)); sys.exit(1)

def measure(path):
    z = zipfile.ZipFile(path)
    names = sorted(z.namelist())
    size = sum(i.file_size for i in z.infolist())
    pub = z.read("app/pubspec.yaml").decode()
    pkgs = sorted(set(re.findall(r"path: \.\./features/([a-z0-9_]+)", pub)))
    feats = json.loads(z.read("build-metadata.json"))["features"]
    return names, size, pkgs, feats

def main():
    bad = 0
    with tempfile.TemporaryDirectory() as tmp:
        a, b = os.path.join(tmp, "small.zip"), os.path.join(tmp, "full.zip")
        export(SMALL, a); export(FULL, b)
        na, sa, pa, fa = measure(a)
        nb, sb, pb, fb = measure(b)
    print("small: %d files, %d bytes, %d packages, features=%s" % (len(na), sa, len(pa), ",".join(fa)))
    print("full : %d files, %d bytes, %d packages, features=%s" % (len(nb), sb, len(pb), ",".join(fb)))
    def ck(name, ok):
        nonlocal bad
        if not ok:
            print("FAIL " + name); bad = 1
    ck("the resolved feature sets differ (the selection reaches the export)", fa != fb and len(fa) < len(fb))
    ck("known limit: the same packages are exported for both selections", pa == pb)
    ck("known limit: the same files are exported for both selections", [n for n in na if n not in ("blueprint.json", "build-metadata.json", "README-EXPORT.md")] ==
       [n for n in nb if n not in ("blueprint.json", "build-metadata.json", "README-EXPORT.md")])
    ck("size differs by under 1 percent", abs(sa - sb) * 100 < sa)
    ck("every store_* package is in the small export", all(p in pa for p in
       ("store_cart", "store_catalog", "store_coupons", "store_favorites", "store_orders", "store_payment", "store_support")))
    print("source baseline OK" if not bad else "source baseline FAILED")
    sys.exit(bad)

main()
