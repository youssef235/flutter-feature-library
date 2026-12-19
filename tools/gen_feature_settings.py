#!/usr/bin/env python3
"""Write the settings screen's copy: every feature's declared settings, in Arabic and English.

The manifests own the contract (`settings`: options, default, label, customerEditable).
The dashboard has to draw those settings for the owner, so it needs the same list
plus the words to put on them. This tool joins the two:

  features/<id>/feature.manifest.json   the options and the default (the truth)
  docs/feature-settings-labels.json     the words, and a shared value vocabulary
  -> app/assets/features/settings.json  what the dashboard reads

A setting or an option with no words stops the tool instead of reaching an owner as
a bare key like "search_sort_enabled". A label for a setting no manifest declares
stops it too, so the words cannot drift away from the manifests.

    tools/gen_feature_settings.py [--check]
"""

import argparse
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FEATURES = os.path.join(ROOT, "features")
LABELS = os.path.join(ROOT, "docs", "feature-settings-labels.json")
OUT = os.path.join(ROOT, "app", "assets", "features", "settings.json")


class LabelError(Exception):
    """The words and the manifests do not line up."""


def _words(entry, where):
    ar = (entry or {}).get("ar")
    en = (entry or {}).get("en")
    if not isinstance(ar, str) or not ar.strip():
        raise LabelError("%s has no Arabic word" % where)
    if not isinstance(en, str) or not en.strip():
        raise LabelError("%s has no English word" % where)
    return {"ar": ar.strip(), "en": en.strip()}


def manifests(features_dir=FEATURES):
    """Every manifest that declares settings, by feature id."""
    out = {}
    for feature_id in sorted(os.listdir(features_dir)):
        path = os.path.join(features_dir, feature_id, "feature.manifest.json")
        if not os.path.isfile(path):
            continue
        with open(path, encoding="utf-8") as f:
            manifest = json.load(f)
        settings = manifest.get("settings") or {}
        if settings:
            out[feature_id] = manifest
    return out


def catalog(labels_path=LABELS, features_dir=FEATURES):
    """The dashboard's copy of every feature's settings."""
    with open(labels_path, encoding="utf-8") as f:
        labels = json.load(f)
    names = labels.get("features") or {}
    words = labels.get("settings") or {}
    shared = labels.get("values") or {}
    features = {}
    used = set()
    for feature_id, manifest in manifests(features_dir).items():
        if feature_id not in names:
            raise LabelError("feature %s has settings but no name in %s"
                             % (feature_id, os.path.basename(labels_path)))
        name = _words(names[feature_id], "feature " + feature_id)
        settings = {}
        for key in sorted(manifest["settings"]):
            declared = manifest["settings"][key]
            dotted = "%s.%s" % (feature_id, key)
            used.add(dotted)
            if dotted not in words:
                raise LabelError("%s is declared in %s but has no words in %s"
                                 % (dotted, feature_id, os.path.basename(labels_path)))
            entry = words[dotted]
            options = declared.get("options") or []
            if not options:
                raise LabelError("%s declares no options" % dotted)
            default = declared.get("default")
            if default not in options:
                raise LabelError("%s has default %r outside its options"
                                 % (dotted, default))
            rendered = []
            overrides = entry.get("options") or {}
            for value in options:
                label = overrides.get(value) or shared.get(value)
                if label is None:
                    raise LabelError(
                        "option %r of %s has no words: add it to settings.%s.options "
                        "or to values" % (value, dotted, dotted))
                rendered.append({"value": value, **_words(label, "option %r of %s" % (value, dotted))})
            settings[key] = {
                "label": _words(entry, dotted),
                "default": default,
                # The manifest may lock a setting (customerEditable false): the
                # dashboard then shows it read-only instead of offering a choice
                # that a build ignores.
                "customerEditable": declared.get("customerEditable", True) is not False,
                "options": rendered,
            }
        features[feature_id] = {"name": name, "settings": settings}
    stale = sorted(set(words) - used)
    if stale:
        raise LabelError("%s carries words for settings no manifest declares: %s"
                         % (os.path.basename(labels_path), ", ".join(stale)))
    return {"schema": 1, "features": features}


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true",
                    help="fail if the file on disk differs from what would be written")
    a = ap.parse_args(argv)
    try:
        text = json.dumps(catalog(), ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    except LabelError as e:
        sys.stderr.write("feature settings: %s\n" % e)
        return 1
    if a.check:
        try:
            with open(OUT, encoding="utf-8") as f:
                same = f.read() == text
        except FileNotFoundError:
            same = False
        if not same:
            sys.stderr.write("%s is stale: run tools/gen_feature_settings.py\n" % OUT)
            return 1
        return 0
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
