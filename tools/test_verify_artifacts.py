#!/usr/bin/env python3
"""tools/verify_artifacts.py must pass a matching source+APK and fail on every mismatch."""
import json, os, subprocess, sys, tempfile, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import export_layout as layout  # the one statement of the export layout

ROOT = "demo_app"  # every export sits under one folder named after the app

def make(tmp, name, feats, shipped=None, pubfeats=None, apkfeats=None, extra_root=False):
    shipped = feats if shipped is None else shipped
    pubfeats = feats if pubfeats is None else pubfeats
    apkfeats = feats if apkfeats is None else apkfeats
    src = os.path.join(tmp, name + ".zip")
    with zipfile.ZipFile(src, "w") as z:
        z.writestr(ROOT + "/" + layout.META, json.dumps({"features": feats}))
        z.writestr(ROOT + "/" + layout.PUBSPEC, "dependencies:\n" + "".join(
            "  feature_%s:\n    path: %s/%s\n" % (f, layout.FEATURES_DIR, f) for f in pubfeats))
        for f in shipped:
            z.writestr("%s/%s/%s/pubspec.yaml" % (ROOT, layout.FEATURES_DIR, f), "name: feature_%s\n" % f)
        if extra_root:
            z.writestr("stray/README.txt", "a second top folder\n")
    apk = os.path.join(tmp, name + ".apk")
    with zipfile.ZipFile(apk, "w") as z:
        z.writestr("lib/arm64-v8a/libapp.so", b"\0".join(b"package:feature_%s/x.dart" % f.encode() for f in apkfeats))
    return src, apk

def run(src, apk, expect=""):
    return subprocess.run([sys.executable, os.path.join(HERE, "verify_artifacts.py"), "--source-zip", src, "--apk", apk, "--expect", expect],
                          capture_output=True, text=True).returncode

def main():
    bad = 0
    with tempfile.TemporaryDirectory() as t:
        F = ["auth", "store_cart"]
        cases = [
            ("match", make(t, "a", F), "auth", 0),
            ("source ships an unpicked feature", make(t, "b", F, shipped=F + ["bookings_flow"]), "", 1),
            ("pubspec has an unpicked feature", make(t, "c", F, pubfeats=F + ["admin"]), "", 1),
            ("APK compiles an unpicked feature", make(t, "d", F, apkfeats=F + ["restaurant_menu"]), "", 1),
            ("APK misses a picked feature", make(t, "e", F, apkfeats=["auth"]), "", 1),
            ("requested id not built", make(t, "f", F), "store_orders", 1),
            ("two top folders", make(t, "g", F, extra_root=True), "", 1),
        ]
        for label, (src, apk), expect, want in cases:
            got = 0 if run(src, apk, expect) == 0 else 1
            print(("ok   " if got == want else "FAIL ") + label)
            bad |= got != want
    sys.exit(bad)

main()
