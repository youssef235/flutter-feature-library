#!/usr/bin/env python3
"""Baseline measurement of the source export (no behaviour change).

Package split, step 1 (store): the store connector is built from parts, one per feature
package or per pair of packages it joins, so a smaller selection exports fewer packages and
files. This test measures two selections of the store template and asserts that. It first
pinned the opposite (the constant zip of the whole-connector design, PR #53); that was
changed on purpose in the step that split StoreConnector.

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
    raw = z.namelist()
    roots = {n.split("/", 1)[0] for n in raw}
    pre = roots.pop() + "/" if len(roots) == 1 and all("/" in n for n in raw) else ""
    names = sorted(n[len(pre):] for n in raw)
    size = sum(i.file_size for i in z.infolist())
    pub = z.read(pre + "pubspec.yaml").decode()
    pkgs = sorted(set(re.findall(r"path: packages/features/([a-z0-9_]+)", pub)))
    feats = json.loads(z.read(pre + "build-metadata.json"))["features"]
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
    meta = ("blueprint.json", "build-metadata.json", "README-EXPORT.md")
    fa_files = [n for n in na if n not in meta]
    fb_files = [n for n in nb if n not in meta]
    ck("the resolved feature sets differ (the selection reaches the export)", fa != fb and len(fa) < len(fb))
    # Changed on purpose (package split, step 1): these used to pin that both
    # selections exported the same packages and files.
    ck("the small selection exports fewer packages", set(pa) < set(pb))
    ck("the small selection exports fewer files", len(fa_files) < len(fb_files) and set(fa_files) < set(fb_files))
    ck("the small export is smaller", sa < sb)
    ck("store_catalog is in the small export", "store_catalog" in pa)
    ck("store packages that were not selected are not in the small export", not any(p in pa for p in
       ("store_cart", "store_coupons", "store_favorites", "store_orders", "store_payment", "store_support")))
    ck("every store_* package is in the full export", all(p in pb for p in
       ("store_cart", "store_catalog", "store_coupons", "store_favorites", "store_orders", "store_payment", "store_support")))
    print("source baseline OK" if not bad else "source baseline FAILED")
    sys.exit(bad)

main()
