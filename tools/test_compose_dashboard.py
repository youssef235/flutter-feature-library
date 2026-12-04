#!/usr/bin/env python3
"""Tests for tools/compose_dashboard.py: one config per app, from its own
features only, with the app's own order, hidden list, labels and look."""

import json
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import compose_dashboard as cd  # noqa: E402

STORE = {
    "name": "متجر أحمد",
    "settings": {
        "template": "store",
        "features": ["auth", "store_catalog", "store_orders"],
        "themeMode": "dark",
        "primaryColor": "#c2410c",
        "secondaryColor": "#0f766e",
        "cardColor": "#1c1917",
        "backgroundColor": "#0c0a09",
    },
}


def blueprint(features, **settings):
    bp = json.loads(json.dumps(STORE))
    bp["settings"]["features"] = features
    bp["settings"].update(settings)
    return bp


class ComposeTest(unittest.TestCase):
    def test_store_app_gets_its_own_collections(self):
        config = cd.compose(STORE, "app_1", "https://api.test")
        ids = [s["id"] for s in config["sections"]]
        self.assertEqual(
            ids,
            [
                "store_catalog.categories",
                "store_catalog.products",
                "store_orders.orders",
            ],
        )
        self.assertEqual([s["order"] for s in config["sections"]], [0, 1, 2])
        self.assertEqual(config["appId"], "app_1")
        self.assertEqual(config["appName"], "متجر أحمد")
        self.assertEqual(config["notice"], "")

    def test_a_collection_carries_what_the_dashboard_renders(self):
        config = cd.compose(STORE, "app_1", "https://api.test")
        products = config["sections"][1]
        self.assertEqual(products["collection"], "products")
        self.assertTrue(products["creatable"])
        self.assertEqual(products["columns"], ["name", "price", "categoryId"])
        self.assertEqual(products["search"], ["name"])
        self.assertEqual(products["filters"], ["categoryId"])
        self.assertEqual(products["pageSize"], 20)
        keys = [f["key"] for f in products["fields"]]
        self.assertIn("categoryId", keys)
        self.assertTrue(all(f["labelKey"] for f in products["fields"]))

    def test_orders_are_not_creatable(self):
        config = cd.compose(STORE, "app_1", "https://api.test")
        orders = [s for s in config["sections"] if s["collection"] == "orders"][0]
        self.assertFalse(orders["creatable"])
        self.assertFalse(orders["deletable"])

    def test_statistics_come_from_the_same_features(self):
        config = cd.compose(STORE, "app_1", "https://api.test")
        ids = [s["id"] for s in config["statistics"]]
        self.assertEqual(
            ids,
            [
                "store_catalog.category_count",
                "store_catalog.product_count",
                "store_orders.order_count",
                "store_orders.preparing_count",
                "store_orders.revenue",
            ],
        )

    def test_a_feature_the_app_does_not_have_adds_nothing(self):
        config = cd.compose(
            blueprint(["auth", "store_orders"]), "app_1", "https://api.test"
        )
        ids = [s["id"] for s in config["sections"]]
        self.assertEqual(ids, ["store_orders.orders"])

    def test_an_app_with_no_admin_features_gets_a_notice(self):
        config = cd.compose(
            blueprint(["auth", "booking_flow", "my_bookings"]),
            "app_2",
            "https://api.test",
        )
        self.assertEqual(config["sections"], [])
        self.assertEqual(config["statistics"], [])
        self.assertIn("مفيش", config["notice"])

    def test_an_unknown_feature_id_is_skipped(self):
        config = cd.compose(
            blueprint(["auth", "not_a_feature", "store_orders"]),
            "app_1",
            "https://api.test",
        )
        self.assertEqual([s["id"] for s in config["sections"]], ["store_orders.orders"])

    def test_the_app_own_order_wins_and_the_rest_follows(self):
        config = cd.compose(
            blueprint(
                ["auth", "store_catalog", "store_orders"],
                dashboard={"order": ["store_orders.orders"]},
            ),
            "app_1",
            "https://api.test",
        )
        self.assertEqual(
            [s["id"] for s in config["sections"]],
            [
                "store_orders.orders",
                "store_catalog.categories",
                "store_catalog.products",
            ],
        )
        self.assertEqual([s["order"] for s in config["sections"]], [0, 1, 2])

    def test_hidden_sections_are_dropped(self):
        config = cd.compose(
            blueprint(
                ["auth", "store_catalog", "store_orders"],
                dashboard={"hidden": ["store_catalog.categories"]},
            ),
            "app_1",
            "https://api.test",
        )
        self.assertEqual(
            [s["id"] for s in config["sections"]],
            ["store_catalog.products", "store_orders.orders"],
        )

    def test_labels_are_the_app_own_words(self):
        config = cd.compose(
            blueprint(
                ["auth", "store_catalog"],
                dashboard={"labels": {"store_catalog.products": "  منتجات المحل  "}},
            ),
            "app_1",
            "https://api.test",
        )
        products = [s for s in config["sections"] if s["collection"] == "products"][0]
        self.assertEqual(products["label"], "منتجات المحل")

    def test_a_long_label_is_cut_and_a_blank_one_ignored(self):
        config = cd.compose(
            blueprint(
                ["auth", "store_catalog"],
                dashboard={
                    "labels": {
                        "store_catalog.products": "ا" * 80,
                        "store_catalog.categories": "   ",
                    }
                },
            ),
            "app_1",
            "https://api.test",
        )
        by_id = {s["id"]: s for s in config["sections"]}
        self.assertEqual(len(by_id["store_catalog.products"]["label"]), 40)
        self.assertIsNone(by_id["store_catalog.categories"]["label"])

    def test_saved_ids_the_app_no_longer_has_are_ignored(self):
        config = cd.compose(
            blueprint(
                ["auth", "store_orders"],
                dashboard={
                    "order": ["gone.section", "store_orders.orders"],
                    "hidden": ["gone.other"],
                    "labels": {"gone.section": "x"},
                },
            ),
            "app_1",
            "https://api.test",
        )
        self.assertEqual([s["id"] for s in config["sections"]], ["store_orders.orders"])

    def test_dashboard_settings_of_the_wrong_shape_are_ignored(self):
        for bad in ("x", 5, ["a"], None):
            config = cd.compose(
                blueprint(["auth", "store_orders"], dashboard=bad),
                "app_1",
                "https://api.test",
            )
            self.assertEqual(len(config["sections"]), 1, bad)

    def test_the_look_is_the_app_own_look(self):
        config = cd.compose(STORE, "app_1", "https://api.test")
        self.assertEqual(
            config["look"],
            {
                "mode": "dark",
                "primary": "#C2410C",
                "secondary": "#0F766E",
                "card": "#1C1917",
                "background": "#0C0A09",
            },
        )

    def test_a_bad_color_falls_back_to_none_and_light_mode(self):
        config = cd.compose(
            blueprint(
                ["auth"],
                themeMode="purple",
                primaryColor="not-a-color",
                secondaryColor="#12345",
            ),
            "app_1",
            "https://api.test",
        )
        self.assertEqual(config["look"]["mode"], "light")
        self.assertIsNone(config["look"]["primary"])
        self.assertIsNone(config["look"]["secondary"])

    def test_the_api_base_is_trimmed(self):
        config = cd.compose(STORE, "app_1", "https://api.test/")
        self.assertEqual(config["apiBase"], "https://api.test")

    def test_no_secret_key_reaches_the_config(self):
        text = json.dumps(cd.compose(STORE, "app_1", "https://api.test")).lower()
        for word in cd.FORBIDDEN:
            self.assertNotIn(word, text)

    def test_two_apps_get_two_different_configs(self):
        a = cd.compose(blueprint(["auth", "store_catalog"]), "app_1", "https://api.test")
        b = cd.compose(blueprint(["auth", "store_orders"]), "app_2", "https://api.test")
        self.assertNotEqual(a["appId"], b["appId"])
        self.assertEqual([s["id"] for s in a["sections"]], ["store_catalog.categories", "store_catalog.products"])
        self.assertEqual([s["id"] for s in b["sections"]], ["store_orders.orders"])

    def test_bad_input_is_refused(self):
        for args in (
            ("not a dict", "app_1", "https://api.test"),
            ({"name": "x"}, "app_1", "https://api.test"),
            (STORE, "", "https://api.test"),
            (STORE, "app_1", ""),
        ):
            with self.assertRaises(cd.BlueprintError):
                cd.compose(*args)


if __name__ == "__main__":
    unittest.main()
