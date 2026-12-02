#!/usr/bin/env python3
"""tools/check_feature_art.py passes on a matching tree and fails on each kind of mismatch."""
import os, subprocess, sys, tempfile
from pathlib import Path

CHECK = Path(__file__).resolve().parent / "check_feature_art.py"
SVG = '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>'


def tree(root, feats, svgs, svg_text=SVG):
    for f in feats:
        d = root / "features" / f
        d.mkdir(parents=True)
        (d / "feature.manifest.json").write_text("{}")
    art = root / "app" / "assets" / "feature_art"
    art.mkdir(parents=True)
    for s in svgs:
        (art / (s + ".svg")).write_text(svg_text)


def run(root):
    return subprocess.run([sys.executable, str(CHECK), "--root", str(root)], capture_output=True, text=True).returncode


def main():
    bad = 0
    cases = [
        ("match", ["a", "b"], ["a", "b"], SVG, 0),
        ("admin is exempt", ["a", "admin"], ["a"], SVG, 0),
        ("missing art", ["a", "b"], ["a"], SVG, 1),
        ("orphaned art", ["a"], ["a", "z"], SVG, 1),
        ("empty svg", ["a"], ["a"], "", 1),
        ("not xml", ["a"], ["a"], "<svg><oops", 1),
        ("wrong root", ["a"], ["a"], "<html/>", 1),
    ]
    for label, feats, svgs, text, want in cases:
        with tempfile.TemporaryDirectory() as t:
            tree(Path(t), feats, svgs, text)
            got = 0 if run(t) == 0 else 1
        print(("ok   " if got == want else "FAIL ") + label)
        bad |= got != want
    sys.exit(bad)


main()
