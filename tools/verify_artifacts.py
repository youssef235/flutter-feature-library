#!/usr/bin/env python3
"""Source = APK = selection gate for one generated app.

  tools/verify_artifacts.py --source-zip app-source.zip --apk app-release.apk [--expect a,b,c]

Fails (exit 1) unless all of these name the same feature set S:
  build-metadata.json "features" in the export (S), the feature packages the export ships
  (features/<id>/ and feature_<id> in app/pubspec.yaml), the feature packages compiled into
  the APK (package:feature_<id>/ in libapp.so), and, when --expect is given, the requested
  ids (every one of them must be in S; S may add the ids the resolver requires).
The export must also carry no unpicked builder code: no features/<id> outside S.
"""
import argparse, json, re, sys, zipfile

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--source-zip", required=True)
    ap.add_argument("--apk", required=True)
    ap.add_argument("--expect", default="")
    a = ap.parse_args()
    z = zipfile.ZipFile(a.source_zip)
    names = z.namelist()
    # The exporter writes the tree under app/, so the metadata can sit at the
    # root or one level down. Read it wherever it is instead of failing on a
    # layout difference that says nothing about the build.
    meta_name = next((n for n in ("build-metadata.json", "app/build-metadata.json")
                      if n in names), None)
    if meta_name is None:
        sys.exit("FAIL: no build-metadata.json in the source zip")
    meta = json.loads(z.read(meta_name))
    S = set(meta["features"])
    shipped = {m.group(1) for n in names for m in [re.match(r"features/([a-z0-9_]+)/", n)] if m}
    pub_name = next((n for n in ("app/pubspec.yaml", "pubspec.yaml")
                     if n in names), "app/pubspec.yaml")
    pub = z.read(pub_name).decode()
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
    print("resolved set (%d): %s" % (len(S), ",".join(sorted(S))))
    print("source dirs=%d pubspec=%d apk=%d" % (len(shipped), len(in_pub), len(in_apk)))
    if bad:
        print("FAIL")
        for b in bad:
            print(" -", b)
        sys.exit(1)
    print("OK: source = APK = selection")

main()
