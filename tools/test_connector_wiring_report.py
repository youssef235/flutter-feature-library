#!/usr/bin/env python3
"""The wiring report reads the real store connector the way the table says."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import connector_wiring_report as w

r = w.report("store")
fac = w.load()
declared = {fac["features"][p]["package"] for p in fac["connectors"]["store"]["packages"]}
bad = []
if set(r["imports"]) != declared:
    bad.append("imports differ from connectors.store.packages: %s vs %s" % (sorted(r["imports"]), sorted(declared)))
if r["events_listened"].get("StoreOrderPlaced") != "feature_store_cart":
    bad.append("StoreOrderPlaced owner: %r" % r["events_listened"].get("StoreOrderPlaced"))
if r["events_listened"].get("StoreProductAddedToCart") != "feature_store_catalog":
    bad.append("StoreProductAddedToCart owner: %r" % r["events_listened"].get("StoreProductAddedToCart"))
for cls_pkg in ("feature_store_cart", "feature_store_orders", "feature_store_favorites"):
    if cls_pkg not in r["feature_lookups"]:
        bad.append("no lookup of " + cls_pkg)
if bad:
    print("\n".join("FAIL " + b for b in bad)); sys.exit(1)
print("connector wiring report: OK (%d imports, %d lookups, %d events)" % (len(r["imports"]), len(r["feature_lookups"]), len(r["events_listened"])))
