#!/usr/bin/env python3
"""The build command must follow the requested artifact.

Runs without Flutter: it only builds the command line and checks the artifact
name rules. `flutter build apk` and `flutter build appbundle` are different
outputs, and asking for an AAB on iOS is a mistake that has to fail early.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ci_app_build import build_command, normalize_artifact  # noqa: E402

DP = "/tmp/defines.json"


def main():
    bad = 0
    if normalize_artifact("", "android") != "apk":
        print("FAIL: empty artifact must mean apk")
        bad += 1
    if normalize_artifact("AAB", "android") != "aab":
        print("FAIL: AAB must normalise to aab")
        bad += 1
    for value, platform in (("zip", "android"), ("aab", "ios")):
        try:
            normalize_artifact(value, platform)
        except SystemExit:
            pass
        else:
            print("FAIL: %r on %s must be refused" % (value, platform))
            bad += 1
    apk = build_command("android", "apk", DP)
    aab = build_command("android", "aab", DP)
    ios = build_command("ios", "apk", DP)
    if apk[2] != "apk" or aab[2] != "appbundle":
        print("FAIL: android target must be apk or appbundle: %s / %s" % (apk[2], aab[2]))
        bad += 1
    if "--release" not in aab or "--dart-define-from-file=" + DP not in aab:
        print("FAIL: aab command lost its release flags or defines")
        bad += 1
    if ios[2] != "ios" or "--no-codesign" not in ios:
        print("FAIL: ios command must stay unsigned")
        bad += 1
    print("build command (aab):", " ".join(aab))
    print("build command (apk):", " ".join(apk))
    if bad:
        sys.exit("%d check(s) failed" % bad)
    print("OK ci_app_build artifact checks")


if __name__ == "__main__":
    main()
