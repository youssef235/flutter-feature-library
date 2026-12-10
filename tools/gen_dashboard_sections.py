#!/usr/bin/env python3
"""Write the platform's list of dashboard pages, per feature, in Arabic.

The platform shows an app owner which dashboard pages their app has, so it
needs the `admin` collections of every feature with the Arabic label each
manifest already declares. This tool writes that list to
`app/assets/dashboard/sections.json`; the platform reads it, and
`tools/compose_dashboard.py` composes the real config for one app.

    tools/gen_dashboard_sections.py [--check]
"""

import argparse
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FEATURES = os.path.join(ROOT, "features")
OUT = os.path.join(ROOT, "app", "assets", "dashboard", "sections.json")


def sections():
    features = {}
    for feature_id in sorted(os.listdir(FEATURES)):
        path = os.path.join(FEATURES, feature_id, "feature.manifest.json")
        if not os.path.isfile(path):
            continue
        with open(path, encoding="utf-8") as f:
            manifest = json.load(f)
        admin = manifest.get("admin") or {}
        if admin.get("status") != "declared":
            continue
        catalog = (manifest.get("strings") or {}).get("catalog") or {}
        out = []
        for collection in admin.get("collections") or []:
            cid = collection.get("id")
            key = (collection.get("label") or {}).get("key")
            if not cid or not key:
                continue
            ar = ((catalog.get(key) or {}).get("ar") or "").strip()
            out.append({"id": "%s.%s" % (feature_id, cid), "collection": cid,
                        "label": ar or cid})
        if out:
            features[feature_id] = out
    return {"schema": 1, "features": features, "platform": platform_pages()}


def platform_pages():
    """Pages every app has, whatever its features are.

    The website is per-app (`/apps/{user}/{app}/site`), not something a feature
    declares, so it cannot come from a manifest. It lives here so the platform
    list and the backend's generated copy of it stay one list.
    """
    return [{"id": "platform.site", "collection": "site", "label": "الموقع"}]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true",
                    help="fail if the file on disk differs from what would be written")
    a = ap.parse_args(argv)
    text = json.dumps(sections(), ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    if a.check:
        try:
            with open(OUT, encoding="utf-8") as f:
                same = f.read() == text
        except FileNotFoundError:
            same = False
        if not same:
            sys.stderr.write("%s is stale: run tools/gen_dashboard_sections.py\n" % OUT)
            return 1
        return 0
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
