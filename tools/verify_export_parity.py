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
            metadata = json.loads(archive.read("build-metadata.json").decode("utf-8"))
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
        print("PASS source feature parity: " + ", ".join(selected))
        return 0
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, json.JSONDecodeError) as error:
        print("FAIL source feature parity: " + str(error), file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
