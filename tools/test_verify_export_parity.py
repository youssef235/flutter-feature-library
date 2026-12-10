#!/usr/bin/env python3
"""Small, build-free tests for export feature extraction and set comparison."""
import json
import os
import tempfile
import unittest

from verify_export_parity import (
    check_web_export,
    compare_feature_lists,
    extract_feature_list,
    parse_features,
)

HERE = os.path.dirname(os.path.abspath(__file__))
FIXTURE = os.path.join(HERE, "fixtures", "export_parity")


class ExportParityTest(unittest.TestCase):
    def test_extracts_feature_list_from_fixed_fixture(self):
        self.assertEqual(extract_feature_list(FIXTURE), ["auth", "store_catalog", "store_cart"])

    def test_detects_missing_and_unexpected_features(self):
        self.assertEqual(
            compare_feature_lists(["auth", "store_catalog"], ["auth", "store_cart"]),
            "missing: store_catalog; unexpected: store_cart",
        )

    def test_matching_lists_pass_even_if_order_differs(self):
        self.assertIsNone(compare_feature_lists(["auth", "store_cart"], ["store_cart", "auth"]))

    def test_rejects_duplicate_selection(self):
        with self.assertRaisesRegex(ValueError, "duplicate"):
            parse_features("auth,auth")

    def _web_export(self, *, manifest_name="متجر ورد", base_href=True, icons=True):
        """A minimal export laid out the way export_source.py writes it."""
        root = tempfile.mkdtemp(prefix="web-export-")
        app = os.path.join(root, "my-app")
        os.makedirs(os.path.join(app, "web"))
        os.makedirs(os.path.join(app, "lib"))
        open(os.path.join(app, "lib", "main_generated.dart"), "w").close()
        href = '<base href="$FLUTTER_BASE_HREF">' if base_href else '<base href="/">'
        with open(os.path.join(app, "web", "index.html"), "w", encoding="utf-8") as handle:
            handle.write("<!DOCTYPE html><html><head>%s</head><body></body></html>" % href)
        with open(os.path.join(app, "web", "_headers"), "w", encoding="utf-8") as handle:
            handle.write("/*\n  X-Frame-Options: SAMEORIGIN\n")
        manifest = {"name": manifest_name, "short_name": manifest_name, "start_url": "."}
        if icons:
            manifest["icons"] = [{"src": "icons/Icon-192.png", "sizes": "192x192"}]
        with open(os.path.join(app, "web", "manifest.json"), "w", encoding="utf-8") as handle:
            json.dump(manifest, handle, ensure_ascii=False)
        return root

    def test_a_complete_web_export_passes(self):
        root = self._web_export()
        self.assertEqual(check_web_export(os.path.join(root, "my-app"), "متجر ورد"), [])

    def test_the_manifest_must_name_the_app(self):
        root = self._web_export(manifest_name="Flutter Demo")
        problems = check_web_export(os.path.join(root, "my-app"), "متجر ورد")
        self.assertEqual(len(problems), 1)
        self.assertIn("manifest.json names", problems[0])

    def test_a_fixed_base_href_is_reported(self):
        root = self._web_export(base_href=False)
        problems = check_web_export(os.path.join(root, "my-app"), "متجر ورد")
        self.assertTrue(any("FLUTTER_BASE_HREF" in problem for problem in problems))

    def test_a_missing_web_folder_is_reported(self):
        root = tempfile.mkdtemp(prefix="web-export-")
        os.makedirs(os.path.join(root, "app", "lib"))
        problems = check_web_export(os.path.join(root, "app"), "متجر ورد")
        self.assertTrue(problems and problems[0].startswith("missing from the export"))

    def test_reads_metadata_inside_the_export_folder(self):
        """export_source.py zips the tree under one folder named after the app."""
        import zipfile
        root = tempfile.mkdtemp(prefix="zip-export-")
        path = os.path.join(root, "export.zip")
        with zipfile.ZipFile(path, "w") as archive:
            archive.writestr("my-app/build-metadata.json", json.dumps({"features": ["auth", "store_cart"]}))
            archive.writestr("my-app/lib/main_generated.dart", "")
        self.assertEqual(extract_feature_list(path), ["auth", "store_cart"])

if __name__ == "__main__":
    unittest.main()
