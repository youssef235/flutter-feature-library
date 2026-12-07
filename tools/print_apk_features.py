#!/usr/bin/env python3
"""Show which selected features are compiled into the built APK, and prove the check can fail.

A release APK keeps no package names: the AOT snapshot drops `package:feature_*` URIs, so
grepping for them finds nothing and proves nothing. What survives are the app's own string
literals. For each selected feature this takes one distinctive UI string out of that
feature's own source in the export, looks for it inside the APK's libapp.so, and reports
present or absent. One feature that was NOT selected supplies a negative control: its marker
must be absent, which is what shows the check can fail rather than always say yes.

Usage: tools/print_apk_features.py [--apk android-app.apk] [--source app-source.zip]

What a "present" line means: that feature's UI code is compiled into this file. It does not
mean every screen of that feature works. What an "absent" line means: either the feature is
not in this APK, or its marker string was dropped by the compiler; the negative control says
which reading the run supports.
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import zipfile

ARABIC = re.compile(r"[\u0600-\u06FF]")
LITERAL = re.compile(r"""['"]([^'"\\\n]{6,80})['"]""")


def literals(path):
    try:
        text = open(path, encoding="utf-8").read()
    except (UnicodeDecodeError, OSError):
        return []
    out = []
    for m in LITERAL.finditer(text):
        s = m.group(1)
        if ARABIC.search(s) and not s.startswith("package:"):
            out.append(s)
    return out


def markers(root, features):
    """One distinctive literal per feature, taken from that feature's own source."""
    counts = {}
    per = {}
    for f in features:
        base = os.path.join(root, "packages", "features", f, "lib")
        seen = []
        for d, _, fs in os.walk(base):
            for name in sorted(fs):
                if name.endswith(".dart"):
                    seen += literals(os.path.join(d, name))
        per[f] = sorted(set(seen), key=lambda s: (-len(s), s))
        for s in per[f]:
            counts[s] = counts.get(s, 0) + 1
    picked = {}
    for f, cands in per.items():
        for s in cands:
            if counts[s] == 1:
                picked[f] = s
                break
    return picked


def apk_blobs(apk, work):
    """Every libapp.so in the APK, extracted, so one grep pass covers all ABIs."""
    out = []
    with zipfile.ZipFile(apk) as z:
        for name in z.namelist():
            if name.startswith("lib/") and name.endswith("libapp.so"):
                dest = os.path.join(work, name.replace("/", "_"))
                with z.open(name) as src, open(dest, "wb") as dst:
                    dst.write(src.read())
                out.append((name, dest))
    return out


def present(blob, marker):
    r = subprocess.run(["grep", "-c", "-a", "-F", "--", marker, blob],
                       capture_output=True, text=True)
    return r.returncode == 0 and int((r.stdout or "0").strip() or 0) > 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apk", default="android-app.apk")
    ap.add_argument("--source", default="app-source.zip")
    a = ap.parse_args()
    for path in (a.apk, a.source):
        if not os.path.exists(path):
            sys.exit("[features] missing %s; nothing to check" % path)

    work = tempfile.mkdtemp()
    with zipfile.ZipFile(a.source) as z:
        z.extractall(work)
    roots = [os.path.join(work, d) for d in os.listdir(work) if os.path.isdir(os.path.join(work, d))]
    if len(roots) != 1:
        sys.exit("[features] the source zip should hold one folder, found %d" % len(roots))
    root = roots[0]
    bp = json.load(open(os.path.join(root, "blueprint.json"), encoding="utf-8"))["settings"]
    selected = bp.get("features", [])
    print("[features] apk: %s (%d bytes)" % (a.apk, os.path.getsize(a.apk)))
    print("[features] selected in this app's blueprint: %d" % len(selected))

    picked = markers(root, selected)
    blobs = apk_blobs(a.apk, work)
    print("[features] searched: %s" % (", ".join(n for n, _ in blobs) or "no libapp.so found"))
    if not blobs:
        sys.exit("[features] the apk carries no libapp.so; this check does not apply")

    missing_marker = [f for f in selected if f not in picked]
    absent = []
    for f in selected:
        if f not in picked:
            continue
        ok = any(present(b, picked[f]) for _, b in blobs)
        print("[features] %-18s %s  %s" % (f, "present" if ok else "ABSENT", picked[f]))
        if not ok:
            absent.append(f)

    # Negative control: a feature the blueprint did not pick. Its marker must be absent,
    # otherwise a "present" line above would mean nothing.
    control = None
    repo_features = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "features")
    for d in sorted(os.listdir(repo_features)):
        if d in selected or d.startswith("."):
            continue
        cands = []
        for sub, _, fs in os.walk(os.path.join(repo_features, d, "lib")):
            for name in sorted(fs):
                if name.endswith(".dart"):
                    cands += literals(os.path.join(sub, name))
        cands = sorted(set(cands), key=lambda s: (-len(s), s))
        if cands:
            control = (d, cands[0])
            break
    if control:
        ok = any(present(b, control[1]) for _, b in blobs)
        print("[features] control %-16s %s  %s (must be ABSENT)"
              % (control[0], "PRESENT - the check cannot fail" if ok else "absent", control[1]))
        if ok:
            sys.exit("[features] the negative control is present: this run proves nothing")

    if missing_marker:
        print("[features] no distinctive marker found for: %s" % ", ".join(missing_marker))
    if absent:
        print("[features] selected but not found in the apk: %s" % ", ".join(absent))
        sys.exit(1)
    print("[features] every selected feature with a marker is present, and the control is absent")


if __name__ == "__main__":
    main()
