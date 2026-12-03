#!/usr/bin/env python3
"""Checks that a built APK contains exactly the features it was composed from.

Usage: verify_apk_features.py APK EXPECTED_IDS [--label LABEL] [--aapt PATH]

EXPECTED_IDS is the comma list `tools/compose.dart` printed ("composed N
features: a,b,c"). The Dart AOT snapshot (lib/arm64-v8a/libapp.so) keeps the
library URI of every compiled package, so the set of `package:feature_<id>/`
strings in it is the set of features that really are in the app. The two sets
must be equal: a missing one means a selected feature was left out, an extra
one means an unselected feature shipped. Exit 0 only when they match.
"""
import re, subprocess, sys, zipfile

def main(argv):
    if len(argv) < 3:
        print(__doc__); return 2
    apk, expected = argv[1], {x for x in argv[2].split(',') if x}
    label = None; aapt = None
    if '--label' in argv: label = argv[argv.index('--label') + 1]
    if '--aapt' in argv: aapt = argv[argv.index('--aapt') + 1]
    z = zipfile.ZipFile(apk)
    names = [n for n in z.namelist() if n.endswith('/libapp.so')]
    if not names:
        print('FAIL: no libapp.so in the APK'); return 1
    ok = True
    for n in sorted(names):
        data = z.read(n)
        found = {m.decode() for m in re.findall(rb'package:feature_([a-z0-9_]+)/', data)}
        missing, extra = expected - found, found - expected
        print(f'{n}: in APK={sorted(found)}')
        if missing: print(f'  FAIL missing (selected, not in APK): {sorted(missing)}'); ok = False
        if extra: print(f'  FAIL extra (in APK, not selected): {sorted(extra)}'); ok = False
    if aapt:
        out = subprocess.run([aapt, 'dump', 'badging', apk], capture_output=True, text=True).stdout
        m = re.search(r"^application-label:'(.*)'$", out, re.M)
        got = m.group(1) if m else None
        print(f'label in APK: {got!r}')
        if label is not None and got != label:
            print(f'  FAIL label expected {label!r}'); ok = False
        pk = re.search(r"^package: name='([^']*)'", out, re.M)
        print(f'package id: {pk.group(1) if pk else None}')
    print('RESULT:', 'MATCH' if ok else 'MISMATCH')
    return 0 if ok else 1

if __name__ == '__main__':
    sys.exit(main(sys.argv))
