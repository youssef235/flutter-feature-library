#!/usr/bin/env python3
"""Small, build-free tests for export feature extraction and set comparison."""
import json
import os
import tempfile
import unittest

from verify_export_parity import compare_feature_lists, extract_feature_list, parse_features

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


if __name__ == "__main__":
    unittest.main()
