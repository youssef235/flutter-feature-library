#!/usr/bin/env python3
"""Compose one app's dashboard config from its blueprint.

The dashboard is one web app that knows nothing about an app type: it renders
what `dashboard.config.json` says. This tool writes that file for one app, so
each app's dashboard has its own sections, its own order and its own look.

Input is the app's `blueprint.json` (the same file the export and the local
runner use):

    {"name": "...", "settings": {"template": "...", "features": ["store_catalog", ...],
                                 "themeMode": "dark", "primaryColor": "#112233", ...,
                                 "dashboard": {"order": [...], "hidden": [...],
                                               "labels": {"...": "..."}}}}

Sections come from the `admin` block each feature's manifest declares. A
feature that declares none contributes nothing (28 of 30 today), so a
restaurant app gets a dashboard with no sections and a plain notice, not a
broken one.

    tools/compose_dashboard.py --blueprint blueprint.json --app-id APP --api-base URL
"""

import argparse
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FEATURES = os.path.join(ROOT, "features")

HEX = re.compile(r"^#?([0-9a-fA-F]{6})$")

# Keys the config never carries: the dashboard asks for its own login and no
# secret is baked into a static build.
FORBIDDEN = ("password", "secret", "token", "apikey", "api_key")


class BlueprintError(ValueError):
    pass


def load_manifest(feature_id):
    path = os.path.join(FEATURES, feature_id, "feature.manifest.json")
    if not os.path.isfile(path):
        return None
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def _hex(value):
    if not isinstance(value, str):
        return None
    m = HEX.match(value.strip())
    return "#" + m.group(1).upper() if m else None


def _look(settings):
    mode = settings.get("themeMode")
    return {
        "mode": mode if mode in ("light", "dark") else "light",
        "primary": _hex(settings.get("primaryColor")),
        "secondary": _hex(settings.get("secondaryColor")),
        "card": _hex(settings.get("cardColor")),
        "background": _hex(settings.get("backgroundColor")),
    }


def _sections(features):
    """Every collection the app's own features declare, in manifest order."""
    out = []
    for feature_id in features:
        manifest = load_manifest(feature_id)
        if not manifest:
            continue
        admin = manifest.get("admin") or {}
        if admin.get("status") != "declared":
            continue
        views = {v.get("collection"): v for v in admin.get("listViews") or []}
        for collection in admin.get("collections") or []:
            cid = collection.get("id")
            if not cid:
                continue
            view = views.get(cid) or {}
            out.append(
                {
                    "id": "%s.%s" % (feature_id, cid),
                    "feature": feature_id,
                    "collection": cid,
                    "labelKey": (collection.get("label") or {}).get("key"),
                    "label": None,
                    "titleKey": collection.get("titleKey"),
                    "subtitleKey": collection.get("subtitleKey"),
                    "creatable": bool(collection.get("creatable")),
                    "deletable": bool(collection.get("deletable")),
                    "fields": [
                        {
                            "key": f.get("key"),
                            "type": f.get("type"),
                            "labelKey": (f.get("label") or {}).get("key"),
                            "required": bool(f.get("required")),
                            "editable": bool(f.get("editable", True)),
                            "options": f.get("options"),
                        }
                        for f in collection.get("fields") or []
                    ],
                    "columns": view.get("columns") or [],
                    "search": view.get("search") or [],
                    "filters": view.get("filters") or [],
                    "pageSize": view.get("pageSize") or 20,
                }
            )
    return out


def _statistics(features):
    out = []
    for feature_id in features:
        manifest = load_manifest(feature_id)
        if not manifest:
            continue
        admin = manifest.get("admin") or {}
        if admin.get("status") != "declared":
            continue
        for stat in admin.get("statistics") or []:
            sid = stat.get("id")
            if sid:
                out.append(
                    {
                        "id": "%s.%s" % (feature_id, sid),
                        "collection": stat.get("collection"),
                        "aggregate": stat.get("aggregate"),
                        "labelKey": (stat.get("label") or {}).get("key"),
                    }
                )
    return out


def _customise(sections, settings):
    """Apply the app's own order, hidden list and labels.

    Only sections that exist can be ordered, hidden or renamed: a saved id the
    app no longer has is ignored, not an error, so removing a feature cannot
    break the dashboard.
    """
    custom = settings.get("dashboard")
    if not isinstance(custom, dict):
        custom = {}
    order = [x for x in custom.get("order") or [] if isinstance(x, str)]
    hidden = {x for x in custom.get("hidden") or [] if isinstance(x, str)}
    labels = custom.get("labels")
    if not isinstance(labels, dict):
        labels = {}

    known = {s["id"]: s for s in sections}
    for sid, text in labels.items():
        if sid in known and isinstance(text, str) and text.strip():
            known[sid]["label"] = text.strip()[:40]

    kept = [s for s in sections if s["id"] not in hidden]
    ranked = [sid for sid in order if sid in {s["id"] for s in kept}]
    head = [next(s for s in kept if s["id"] == sid) for sid in dict.fromkeys(ranked)]
    tail = [s for s in kept if s["id"] not in set(ranked)]
    return head + tail


def compose(blueprint, app_id, api_base):
    if not isinstance(blueprint, dict):
        raise BlueprintError("blueprint must be an object")
    settings = blueprint.get("settings")
    if not isinstance(settings, dict):
        raise BlueprintError("blueprint has no settings")
    features = [f for f in settings.get("features") or [] if isinstance(f, str)]
    if not app_id or not isinstance(app_id, str):
        raise BlueprintError("app id is required")
    if not api_base or not isinstance(api_base, str):
        raise BlueprintError("api base is required")

    sections = _customise(_sections(features), settings)
    for i, section in enumerate(sections):
        section["order"] = i

    config = {
        "schema": 1,
        "appId": app_id,
        "appName": blueprint.get("name") or "",
        "apiBase": api_base.rstrip("/"),
        "template": settings.get("template") or "",
        "look": _look(settings),
        "sections": sections,
        "statistics": _statistics(features),
        "notice": "" if sections else "مفيش صفحات إدارة للتطبيق ده لسه.",
    }
    blob = json.dumps(config, ensure_ascii=False).lower()
    for word in FORBIDDEN:
        if word in blob:
            raise BlueprintError("config carries a %r key" % word)
    return config


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--blueprint", required=True)
    ap.add_argument("--app-id", required=True)
    ap.add_argument("--api-base", required=True)
    ap.add_argument("--out")
    a = ap.parse_args(argv)
    with open(a.blueprint, encoding="utf-8") as f:
        blueprint = json.load(f)
    config = compose(blueprint, a.app_id, a.api_base)
    text = json.dumps(config, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    if a.out:
        with open(a.out, "w", encoding="utf-8") as f:
            f.write(text)
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
