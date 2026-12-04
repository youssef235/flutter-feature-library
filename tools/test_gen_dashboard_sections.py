#!/usr/bin/env python3
"""Tests for tools/gen_dashboard_sections.py."""

import json
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_dashboard_sections as g  # noqa: E402


class SectionsTest(unittest.TestCase):
    def setUp(self):
        self.data = g.sections()

    def test_store_catalog_pages_are_arabic(self):
        pages = self.data["features"]["store_catalog"]
        self.assertEqual([p["id"] for p in pages],
                         ["store_catalog.categories", "store_catalog.products"])
        self.assertEqual([p["label"] for p in pages], ["الأقسام", "المنتجات"])

    def test_store_orders_is_orders(self):
        pages = self.data["features"]["store_orders"]
        self.assertEqual([p["collection"] for p in pages], ["orders"])
        self.assertEqual(pages[0]["label"], "الطلبات")

    def test_every_entry_has_an_id_and_a_label(self):
        for feature, pages in self.data["features"].items():
            for page in pages:
                self.assertTrue(page["id"].startswith(feature + "."))
                self.assertTrue(page["label"])

    def test_a_feature_without_admin_is_absent(self):
        self.assertNotIn("auth", self.data["features"])
        self.assertNotIn("booking_flow", self.data["features"])

    def test_the_file_on_disk_is_current(self):
        self.assertEqual(g.main(["--check"]), 0)


if __name__ == "__main__":
    unittest.main()
