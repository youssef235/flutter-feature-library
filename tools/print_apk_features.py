#!/usr/bin/env python3
"""Show which selected features are compiled into the built APK, and prove the check can fail.

Correction (measured 10 Dec 2026, build of 18:20): a release APK of ours DOES keep the
`package:feature_<id>/` library URIs in libapp.so, on all three ABIs, so
verify_apk_features.py is the stronger check and runs on release builds too. The claim that
the AOT snapshot drops them was wrong for these builds. What this script adds on top is a
per-feature screen marker, i.e. evidence that the feature's own UI text is in the app. For each selected feature this takes one distinctive UI string out of that
feature's own source in the export, looks for it inside the APK's libapp.so, and reports
present or absent. One feature that was NOT selected supplies a negative control: its marker
must be absent, which is what shows the check can fail rather than always say yes.

Usage: tools/print_apk_features.py [--apk android-app.apk] [--source app-source.zip]

Encoding: Dart stores a non-Latin string as UTF-16 in the snapshot, so the
search covers UTF-8 and UTF-16LE. A source literal containing ${...} is built at
run time and is skipped as a marker.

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
        # A literal with ${...} is built at run time, so the binary never holds
        # it as one piece: it can never be a marker.
        if ARABIC.search(s) and '$' not in s and not s.startswith("package:"):
            out.append(s)
    return out


def features_dir(root):
    """Where the exported source keeps its feature packages.

    The export lays them out at `features/`; older exports used
    `packages/features/`. Read whichever is there instead of assuming one.
    """
    for rel in ("packages/features", "features"):
        path = os.path.join(root, rel)
        if os.path.isdir(path):
            return path
    return os.path.join(root, "features")


def markers(root, features):
    """One distinctive literal per feature, taken from that feature's own source."""
    counts = {}
    per = {}
    base_dir = features_dir(root)
    for f in features:
        base = os.path.join(base_dir, f, "lib")
        seen = []
        for d, _, fs in os.walk(base):
            for name in sorted(fs):
                if name.endswith(".dart"):
                    seen += literals(os.path.join(d, name))
        per[f] = sorted(set(seen), key=lambda s: (-len(s), s))
        for s in per[f]:
            counts[s] = counts.get(s, 0) + 1
    # Several candidates per feature: one literal can be absent from the
    # binary even when the feature is there (a branch the compiler dropped, a
    # string built in two pieces), and one absent marker would read as a
    # missing feature. Present on any of them is present.
    picked = {}
    for f, cands in per.items():
        picked[f] = [s for s in cands if counts[s] == 1][:8]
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
    """True when the marker sits in the AOT snapshot.

    Dart keeps a non-Latin string as UTF-16 inside libapp.so, so a UTF-8 byte
    search finds nothing there while the text is plainly in the app. Search
    both encodings: UTF-8 for ASCII markers, UTF-16LE for the Arabic ones.
    """
    data = open(blob, "rb").read()
    return (marker.encode("utf-8") in data
            or marker.encode("utf-16-le") in data)


PKG_RE = re.compile(r"app\.a[0-9a-f]{16}")


def apk_package(apk):
    """The package id from the apk's binary manifest.

    Our composed apps carry `app.a<16 hex of sha256(appId)>`, so the id is the
    app's own identity and the only thing that ties an apk to a source export.
    """
    with zipfile.ZipFile(apk) as z:
        try:
            m = z.read("AndroidManifest.xml")
        except KeyError:
            return None
    found = set(PKG_RE.findall(m.decode("utf-16-le", errors="ignore")))
    return found.pop() if len(found) == 1 else None


def source_package(root, bp):
    """The package id the source export says it was built as, and where it said it."""
    pkg = (bp.get("packageId") or "").strip()
    if pkg:
        return pkg, "blueprint.settings.packageId"
    md = os.path.join(root, "build-metadata.json")
    if os.path.exists(md):
        app_id = (json.load(open(md, encoding="utf-8")) or {}).get("app_id")
        if app_id:
            return "app.a" + hashlib.sha256(app_id.encode()).hexdigest()[:16], "build-metadata.app_id"
    return None, None


def apk_feature_uris(blobs):
    """The features whose libraries really are in the AOT snapshot."""
    uris = set()
    for _, path in blobs:
        with open(path, "rb") as fh:
            uris |= {m.decode() for m in re.findall(rb"package:feature_([a-z0-9_]+)/", fh.read())}
    return uris


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apk", default="android-app.apk")
    ap.add_argument("--source", default="app-source.zip")
    ap.add_argument("--inspect-drift", action="store_true",
                    help="print the per-feature table even when the source zip is not the build that produced this apk")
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

    # Pairing. Before this check, a source zip for a different app could be handed
    # in and its features judged against this apk: that is how a false "feature is
    # missing" reaches a person. Refuse instead of judging.
    apk_pkg = apk_package(a.apk)
    src_pkg, src_where = source_package(root, bp)
    if not apk_pkg:
        sys.exit("[features] REFUSED: no package id in the apk's manifest, so nothing ties this source zip to it")
    if not src_pkg:
        sys.exit("[features] REFUSED: %s carries no app id (blueprint settings.packageId or build-metadata.app_id)" % a.source)
    if apk_pkg != src_pkg:
        sys.exit("[features] REFUSED: the apk is %s and the source zip is %s (from %s); judging one build's apk against another build's blueprint proves nothing"
                 % (apk_pkg, src_pkg, src_where))
    print("[features] pairing: apk %s == source %s (%s)" % (apk_pkg, src_pkg, src_where))
    print("[features] selected in this app's blueprint: %d" % len(selected))

    picked = markers(root, selected)
    blobs = apk_blobs(a.apk, work)
    print("[features] searched: %s" % (", ".join(n for n, _ in blobs) or "no libapp.so found"))
    if not blobs:
        sys.exit("[features] the apk carries no libapp.so; this check does not apply")

    # The source zip has to be the build that produced this apk, not a sibling of it.
    in_apk = apk_feature_uris(blobs)
    extra = sorted(in_apk - set(selected))
    not_built = sorted(set(selected) - in_apk)
    if in_apk:
        print("[features] in the apk: %d feature(s)" % len(in_apk))
    if extra:
        print("[features] in the apk but not in this source zip: %s" % ", ".join(extra))
        if not a.inspect_drift:
            sys.exit("[features] REFUSED: %s is not the build that produced this apk (it does not know about %s). Get the source zip exported with this build, or pass --inspect-drift to read the table knowing it is a different build."
                     % (a.source, ", ".join(extra)))
    if not_built:
        print("[features] selected here but absent from the apk: %s" % ", ".join(not_built))

    missing_marker = [f for f in selected if f not in picked]
    absent = []
    for f in selected:
        cands = picked.get(f) or []
        if not cands:
            continue
        hit = next((m for m in cands if any(present(b, m) for _, b in blobs)), None)
        print("[features] %-18s %s  %s" % (f, "present" if hit else "ABSENT",
                                           hit or (cands[0] + " (+%d more)" % (len(cands) - 1))))
        if hit is None:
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
