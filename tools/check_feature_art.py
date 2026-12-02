#!/usr/bin/env python3
"""Check that every feature manifest has matching card art, and vice versa.

  tools/check_feature_art.py [--root DIR]

Every features/<id>/feature.manifest.json needs app/assets/feature_art/<id>.svg, and every
SVG needs a feature. The SVG must be non-empty, well-formed XML with an <svg> root.
EXEMPT lists platform-internal modules that are in no template and never shown as a card.
"""

import argparse
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# admin: builder-only module, in no template and not generated into apps (no card).
EXEMPT = {"admin"}


def svg_problem(path: Path):
    try:
        if path.stat().st_size == 0:
            return "empty file"
        root = ET.parse(path).getroot()
    except ET.ParseError as e:
        return "not well-formed XML (%s)" % e
    if root.tag.split("}")[-1] != "svg":
        return "root element is not <svg>"
    return None


def main(argv=None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(ROOT))
    root = Path(ap.parse_args(argv).root)
    features_dir = root / "features"
    art_dir = root / "app" / "assets" / "feature_art"
    if not art_dir.is_dir():
        print(f"art directory missing: {art_dir}", file=sys.stderr)
        return 1

    catalog_features = {
        manifest.parent.name
        for manifest in features_dir.glob("*/feature.manifest.json")
    } - EXEMPT
    art_files = {path.stem: path for path in art_dir.glob("*.svg") if path.is_file()}

    missing_art = sorted(catalog_features - set(art_files))
    orphaned_art = sorted(set(art_files) - catalog_features)
    broken = sorted((n, svg_problem(p)) for n, p in art_files.items() if svg_problem(p))

    if not (missing_art or orphaned_art or broken):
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
    if broken:
        print("Invalid SVG files:")
        for name, why in broken:
            print(f"  - {name}.svg: {why}")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
