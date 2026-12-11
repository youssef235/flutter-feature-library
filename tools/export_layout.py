"""The one layout of a generated-app source zip.

`export_source.py` writes this layout and every script that reads an export
imports this module, so a reader cannot drift away from the writer again. Every
entry sits under ONE top folder named after the app; nothing lands on the
archive root.
"""
META = "build-metadata.json"          # <root>/build-metadata.json
PUBSPEC = "pubspec.yaml"              # <root>/pubspec.yaml
FEATURES_DIR = "packages/features"    # <root>/packages/features/<feature id>/


def root_of(names):
    """The single top folder of an export, checked rather than assumed."""
    tops = {n.split("/", 1)[0] for n in names if n.strip()}
    if len(tops) != 1:
        raise SystemExit("FAIL: an export has exactly one top folder, found %s" % sorted(tops))
    loose = [n for n in names if "/" not in n]
    if loose:
        raise SystemExit("FAIL: these entries sit on the archive root: %s" % loose[:5])
    return tops.pop()
