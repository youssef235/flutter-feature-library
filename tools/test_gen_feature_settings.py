#!/usr/bin/env python3
"""Tests for tools/gen_feature_settings.py."""

import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_feature_settings as g  # noqa: E402


class CatalogTest(unittest.TestCase):
    def setUp(self):
        self.data = g.catalog()

    def test_every_manifest_setting_is_in_the_copy(self):
        declared = {
            "%s.%s" % (fid, key)
            for fid, manifest in g.manifests().items()
            for key in manifest["settings"]
        }
        present = {
            "%s.%s" % (fid, key)
            for fid, feature in self.data["features"].items()
            for key in feature["settings"]
        }
        self.assertEqual(present, declared)

    def test_options_come_from_the_manifest_in_order(self):
        calories = self.data["features"]["catalog"]["settings"]["calories"]
        self.assertEqual([o["value"] for o in calories["options"]],
                         ["visible", "hidden"])
        self.assertEqual(calories["default"], "visible")
        self.assertEqual(calories["label"]["ar"], "السعرات على الصنف")

    def test_a_locked_setting_says_so(self):
        self.assertFalse(
            self.data["features"]["profile"]["settings"]["avatar"]["customerEditable"])

    def test_every_option_has_both_words(self):
        for fid, feature in self.data["features"].items():
            for key, setting in feature["settings"].items():
                self.assertTrue(setting["label"]["ar"], "%s.%s" % (fid, key))
                for option in setting["options"]:
                    self.assertTrue(option["ar"], "%s.%s" % (fid, key))
                    self.assertTrue(option["en"], "%s.%s" % (fid, key))

    def test_the_file_on_disk_is_current(self):
        self.assertEqual(g.main(["--check"]), 0)


class LabelGuardTest(unittest.TestCase):
    def _tree(self, manifest, labels):
        root = tempfile.mkdtemp()
        feat = os.path.join(root, "features", "demo")
        os.makedirs(feat)
        with open(os.path.join(feat, "feature.manifest.json"), "w") as f:
            json.dump(manifest, f)
        path = os.path.join(root, "labels.json")
        with open(path, "w") as f:
            json.dump(labels, f)
        return path, os.path.join(root, "features")

    def test_a_setting_with_no_words_is_refused(self):
        manifest = {"id": "demo", "label": "Demo",
                    "settings": {"mode": {"options": ["a", "b"], "default": "a"}}}
        labels = {"features": {"demo": {"en": "Demo", "ar": "تجربة"}},
                  "values": {"a": {"en": "A", "ar": "أ"}},
                  "settings": {}}
        path, features = self._tree(manifest, labels)
        with self.assertRaises(g.LabelError):
            g.catalog(path, features)

    def test_an_option_with_no_words_is_refused(self):
        manifest = {"id": "demo", "label": "Demo",
                    "settings": {"mode": {"options": ["a", "b"], "default": "a"}}}
        labels = {"features": {"demo": {"en": "Demo", "ar": "تجربة"}},
                  "values": {"a": {"en": "A", "ar": "أ"}},
                  "settings": {"demo.mode": {"en": "Mode", "ar": "الوضع"}}}
        path, features = self._tree(manifest, labels)
        with self.assertRaises(g.LabelError):
            g.catalog(path, features)

    def test_words_for_a_setting_no_manifest_declares_are_refused(self):
        manifest = {"id": "demo", "label": "Demo",
                    "settings": {"mode": {"options": ["a"], "default": "a"}}}
        labels = {"features": {"demo": {"en": "Demo", "ar": "تجربة"}},
                  "values": {"a": {"en": "A", "ar": "أ"}},
                  "settings": {"demo.mode": {"en": "Mode", "ar": "الوضع"},
                               "demo.gone": {"en": "Gone", "ar": "راح"}}}
        path, features = self._tree(manifest, labels)
        with self.assertRaises(g.LabelError):
            g.catalog(path, features)


if __name__ == "__main__":
    unittest.main()
