#!/usr/bin/env python3
"""Source = APK = selection gate for one generated app.

  tools/verify_artifacts.py --source-zip app-source.zip --apk app-release.apk [--expect a,b,c]

The export layout is not guessed here: tools/export_layout.py is the one place
that says where an export keeps its files, and export_source.py writes them
through the same module.

Fails (exit 1) unless all of these name the same feature set S:
  build-metadata.json "features" in the export (S), the feature packages the export ships
  (<root>/packages/features/<id>/ and feature_<id> in <root>/pubspec.yaml), the feature
  packages compiled into the APK (package:feature_<id>/ in libapp.so), and, when --expect is
  given, the requested ids (every one of them must be in S; S may add the ids the resolver
  requires). The export must also carry no unpicked builder code: no feature folder outside S.
"""
import argparse, json, os, re, sys, zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import export_layout as layout


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--source-zip", required=True)
    ap.add_argument("--apk", required=True)
    ap.add_argument("--expect", default="")
    a = ap.parse_args()
    z = zipfile.ZipFile(a.source_zip)
    names = z.namelist()
    root = layout.root_of(names)
    meta = json.loads(z.read(root + "/" + layout.META))
    S = set(meta["features"])
    features_prefix = root + "/" + layout.FEATURES_DIR + "/"
    shipped = {n[len(features_prefix):].split("/")[0]
               for n in names if n.startswith(features_prefix) and "/" in n[len(features_prefix):]}
    pub = z.read(root + "/" + layout.PUBSPEC).decode()
    in_pub = set(re.findall(r"^  feature_([a-z0-9_]+):", pub, re.M))
    apk = zipfile.ZipFile(a.apk)
    so = [n for n in apk.namelist() if n.endswith("/libapp.so")]
    if not so:
        sys.exit("FAIL: no libapp.so in the APK")
    in_apk = {x.decode() for x in re.findall(rb"package:feature_([a-z0-9_]+)/", apk.read(so[0]))}
    bad = []
    expect = {x for x in a.expect.split(",") if x}
    for label, got in (("source features/ dirs", shipped), ("source pubspec", in_pub), ("APK compiled", in_apk)):
        if got != S:
            bad.append("%s != resolved set: extra=%s missing=%s" % (label, sorted(got - S), sorted(S - got)))
    if expect - S:
        bad.append("requested but not in the build: %s" % sorted(expect - S))
    print("export root: %s" % root)
    print("resolved set (%d): %s" % (len(S), ",".join(sorted(S))))
    print("source dirs=%d pubspec=%d apk=%d" % (len(shipped), len(in_pub), len(in_apk)))
    if bad:
        print("FAIL")
        for b in bad:
            print(" -", b)
        sys.exit(1)
    print("OK: source = APK = selection")


main()
