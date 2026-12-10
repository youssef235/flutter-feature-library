#!/usr/bin/env python3
"""Verify that an exported source archive contains the requested feature set.

The extraction and comparison helpers are intentionally independent from the
export command so CI platform adapters can reuse them for web and APK outputs.
"""
import argparse
import json
import os
import subprocess
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def parse_features(value):
    """Parse a comma-separated feature list, rejecting empty and duplicate IDs."""
    features = [part.strip() for part in value.split(",") if part.strip()]
    if not features:
        raise ValueError("at least one feature must be selected")
    duplicates = sorted({feature for feature in features if features.count(feature) > 1})
    if duplicates:
        raise ValueError("duplicate selected feature(s): " + ", ".join(duplicates))
    return features


def extract_feature_list(source):
    """Read the generated feature list from an export ZIP or extracted directory."""
    if os.path.isdir(source):
        metadata_path = os.path.join(source, "build-metadata.json")
        with open(metadata_path, encoding="utf-8") as handle:
            metadata = json.load(handle)
    else:
        with zipfile.ZipFile(source) as archive:
            names = archive.namelist()
            member = "build-metadata.json" if "build-metadata.json" in names else None
            if member is None:
                # The export zips its tree under one folder named after the app,
                # so the metadata sits one level down.
                candidates = [name for name in names if name.endswith("/build-metadata.json")]
                if len(candidates) != 1:
                    raise ValueError("build-metadata.json is not at the archive root or in a single folder")
                member = candidates[0]
            metadata = json.loads(archive.read(member).decode("utf-8"))
    features = metadata.get("features")
    if not isinstance(features, list) or any(not isinstance(x, str) or not x for x in features):
        raise ValueError("build-metadata.json must contain a string-list 'features'")
    return features


def compare_feature_lists(expected, actual):
    """Return an actionable mismatch description, or None when the sets match."""
    expected_set, actual_set = set(expected), set(actual)
    missing = sorted(expected_set - actual_set)
    extra = sorted(actual_set - expected_set)
    if not missing and not extra:
        return None
    parts = []
    if missing:
        parts.append("missing: " + ", ".join(missing))
    if extra:
        parts.append("unexpected: " + ", ".join(extra))
    return "; ".join(parts)


# What a site build needs from the export, on top of the feature list: the web
# shell Flutter builds from, the PWA manifest a browser reads, the host headers
# a static host applies, and the entry point the site is built with.
WEB_FILES = ("web/index.html", "web/manifest.json", "web/_headers", "lib/main_generated.dart")


def _read_text(path):
    with open(path, encoding="utf-8", errors="replace") as handle:
        return handle.read()


def _read_member(source, suffix):
    """The text of the export file ending with [suffix], or None when absent.

    The export is either a directory or a ZIP whose tree sits under one folder
    named after the app, so a file is found by its path suffix.
    """
    if os.path.isdir(source):
        for base, _dirs, files in os.walk(source):
            for name in files:
                full = os.path.join(base, name)
                rel = os.path.relpath(full, source).replace(os.sep, "/")
                if rel == suffix or rel.endswith("/" + suffix):
                    return _read_text(full)
        return None
    with zipfile.ZipFile(source) as archive:
        for member in archive.namelist():
            if member == suffix or member.endswith("/" + suffix):
                return archive.read(member).decode("utf-8", "replace")
    return None


def check_web_export(source, app_name):
    """Return the reasons the export cannot be built and served as a site, or [].

    A generated app is a website when the export carries the web shell, the
    manifest names the app, and the entry point the site build uses is there.
    The bundle is served under a path as well as at a domain root, so the base
    href has to stay the placeholder Flutter replaces.
    """
    problems = []
    texts = {}
    missing = []
    for name in WEB_FILES:
        text = _read_member(source, name)
        if text is None:
            missing.append(name)
        else:
            texts[name] = text
    if missing:
        problems.append("missing from the export: " + ", ".join(missing))
        return problems

    if "$FLUTTER_BASE_HREF" not in texts["web/index.html"]:
        problems.append("web/index.html has no $FLUTTER_BASE_HREF placeholder, so the site cannot be served under a path")

    manifest = json.loads(texts["web/manifest.json"])
    if manifest.get("name") != app_name:
        problems.append("web/manifest.json names %r, not the app name %r" % (manifest.get("name"), app_name))
    if not manifest.get("icons"):
        problems.append("web/manifest.json carries no icons")
    return problems


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--features", required=True, help="comma-separated selected feature IDs")
    parser.add_argument("--template", default="store")
    parser.add_argument("--app-id", default="parity-check")
    parser.add_argument("--app-name", default="Parity check")
    parser.add_argument("--theme-mode", default="light")
    parser.add_argument("--primary", default="")
    parser.add_argument("--secondary", default="")
    args = parser.parse_args(argv)

    try:
        selected = parse_features(args.features)
        with __import__("tempfile").TemporaryDirectory(prefix="export-parity-") as tmp:
            output = os.path.join(tmp, "source.zip")
            command = [sys.executable, os.path.join(ROOT, "tools", "export_source.py"),
                       "--template", args.template, "--app-id", args.app_id,
                       "--app-name", args.app_name, "--out", output,
                       "--features", ",".join(selected), "--theme-mode", args.theme_mode,
                       "--primary", args.primary, "--secondary", args.secondary]
            result = subprocess.run(command, cwd=ROOT, text=True, capture_output=True)
            if result.returncode:
                sys.stderr.write(result.stdout + result.stderr)
                return result.returncode
            actual = extract_feature_list(output)
            mismatch = compare_feature_lists(selected, actual)
            if mismatch:
                print("FAIL source feature parity: " + mismatch, file=sys.stderr)
                return 1
            problems = check_web_export(output, args.app_name)
        print("PASS source feature parity: " + ", ".join(selected))
        if problems:
            for problem in problems:
                print("FAIL web export: " + problem, file=sys.stderr)
            return 1
        print("PASS web export: shell, manifest and site entry point present")
        return 0
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, json.JSONDecodeError) as error:
        print("FAIL source feature parity: " + str(error), file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
