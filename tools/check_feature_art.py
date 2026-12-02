#!/usr/bin/env python3
"""Check that every feature manifest has matching card art, and vice versa."""

from pathlib import Path
import sys


ROOT = Path(__file__).resolve().parent.parent
FEATURES_DIR = ROOT / "features"
ART_DIR = ROOT / "app" / "assets" / "feature_art"


def main() -> int:
    if not ART_DIR.is_dir():
        print(f"art directory missing: {ART_DIR}", file=sys.stderr)
        return 1

    catalog_features = {
        manifest.parent.name
        for manifest in FEATURES_DIR.glob("*/feature.manifest.json")
    }
    art_features = {path.stem for path in ART_DIR.glob("*.svg") if path.is_file()}

    missing_art = sorted(catalog_features - art_features)
    orphaned_art = sorted(art_features - catalog_features)

    if not missing_art and not orphaned_art:
        print(f"Feature art matches catalog ({len(catalog_features)} features).")
        return 0

    if missing_art:
        print("Features missing SVG art:")
        for feature in missing_art:
            print(f"  - {feature}")
    if orphaned_art:
        print("Orphaned SVG files (no catalog feature):")
        for feature in orphaned_art:
            print(f"  - {feature}.svg")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
