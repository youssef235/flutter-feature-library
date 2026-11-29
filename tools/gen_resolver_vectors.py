#!/usr/bin/env python3
"""P2-C step 1: generates docs/contracts/resolver-vectors.json.

The reference resolver below exists only to compute expected outputs
consistently. It is NOT the product Resolver (that is Dart, step 2, after the
vectors are accepted). Expectations follow docs/PLATFORM_VISION.md section 4.
Usage: tools/gen_resolver_vectors.py [--check]   (--check: fail if file differs)
"""
import glob, json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs/contracts/resolver-vectors.json")
CODES = ["UNKNOWN_FEATURE", "MISSING_REQUIREMENT", "CONFLICT", "CYCLE",
         "AMBIGUOUS_PROVIDER", "SETTING_INVALID", "SETTING_CONSTRAINT",
         "TARGET_UNSUPPORTED", "SCHEMA_TOO_NEW", "SCHEMA_INVALID"]
ALL_TARGETS = ["android", "ios", "web", "desktop"]


def norm(m):
    return {"id": m["id"], "requires": m.get("requires", []),
            "conflicts": m.get("conflicts", []), "provides": m.get("provides", []),
            "settings": m.get("settings", {}), "constraints": m.get("constraints", []),
            "targets": m.get("targets", ALL_TARGETS)}


def resolve(catalog, bp):
    cat = {f["id"]: norm(f) for f in catalog}
    fail = lambda errs: {"ok": False, "features": [], "added": [],
                         "errors": sorted(errs, key=lambda e: (e["code"], e["feature"], e["ref"])),
                         "warnings": []}
    E = lambda c, f, r="": {"code": c, "feature": f, "ref": r}
    if isinstance(bp.get("schema_version"), int) and bp["schema_version"] > 1:
        return fail([E("SCHEMA_TOO_NEW", "", str(bp["schema_version"]))])
    errs = []
    keys = {"schema_version": int, "features": list, "capabilityChoices": dict, "targets": list}
    for k in sorted(bp):
        if k == "template":
            if bp[k] is not None and not isinstance(bp[k], dict):
                errs.append(E("SCHEMA_INVALID", "", k))
        elif k not in keys or isinstance(bp[k], bool) or not isinstance(bp[k], keys[k]):
            errs.append(E("SCHEMA_INVALID", "", k))
        elif k == "features" and any(not isinstance(f, dict) or not isinstance(f.get("id"), str) or not isinstance(f.get("settings", {}), dict) for f in bp[k]):
            errs.append(E("SCHEMA_INVALID", "", k))
        elif k == "capabilityChoices" and any(not isinstance(v, str) for v in bp[k].values()):
            errs.append(E("SCHEMA_INVALID", "", k))
        elif k == "targets" and any(not isinstance(v, str) for v in bp[k]):
            errs.append(E("SCHEMA_INVALID", "", k))
    for k in list(keys) + ["template"]:
        if k not in bp:
            errs.append(E("SCHEMA_INVALID", "", k))
    if errs:
        return fail(errs)
    chosen = {}
    for f in bp["features"]:
        if f["id"] not in cat:
            errs.append(E("UNKNOWN_FEATURE", f["id"]))
        else:
            chosen[f["id"]] = f.get("settings", {})
    choices = bp["capabilityChoices"]
    for cap, fid in sorted(choices.items()):
        if fid not in cat:
            errs.append(E("UNKNOWN_FEATURE", fid, cap))
    if errs:
        return fail(errs)
    reason = {i: "chosen" for i in chosen}
    queue = sorted(reason)
    used_caps = set()
    qi = 0
    while qi < len(queue):  # BFS, sorted per wave => first requirer is deterministic
        cur = queue[qi]; qi += 1
        for r in cat[cur]["requires"]:
            if r["kind"] == "feature":
                if r["id"] in reason:
                    continue
                if r["autoAdd"] and r["id"] in cat:
                    reason[r["id"]] = "required_by:" + cur; queue.append(r["id"])
                else:
                    errs.append(E("MISSING_REQUIREMENT", cur, r["id"]))
            else:
                cap = r["id"]; used_caps.add(cap)
                if any(cap in cat[i]["provides"] for i in reason):
                    continue
                pick = choices.get(cap)
                provs = sorted(i for i in cat if cap in cat[i]["provides"])
                if pick is not None and pick not in provs:
                    errs.append(E("MISSING_REQUIREMENT", cur, cap)); continue
                if pick is None:
                    if len(provs) > 1:
                        errs.append(E("AMBIGUOUS_PROVIDER", cur, cap)); continue
                    if not provs:
                        errs.append(E("MISSING_REQUIREMENT", cur, cap)); continue
                    pick = provs[0]
                if r["autoAdd"]:
                    reason[pick] = "capability:" + cap; queue.append(pick)
                else:
                    errs.append(E("MISSING_REQUIREMENT", cur, cap))
    final = sorted(reason)
    # rule 4: cycles over feature-kind requires inside the final set
    edges = {i: sorted(r["id"] for r in cat[i]["requires"] if r["kind"] == "feature" and r["id"] in reason) for i in final}
    def reach(a):
        seen, st = set(), list(edges[a])
        while st:
            x = st.pop()
            if x not in seen:
                seen.add(x); st += edges[x]
        return seen
    rc = {i: reach(i) for i in final}
    done = set()
    for i in final:
        if i in rc[i] and i not in done:
            comp = sorted(j for j in final if j in rc[i] and i in rc[j]) or [i]
            comp = sorted(set(comp) | {i})
            done |= set(comp)
            for m in comp:
                errs.append(E("CYCLE", m, comp[0]))
    # rule 3: conflicts
    for i in final:
        for c in cat[i]["conflicts"]:
            if c["kind"] == "feature" and c["id"] in reason and c["id"] != i:
                errs.append(E("CONFLICT", i, c["id"]))
            if c["kind"] == "capability" and any(c["id"] in cat[j]["provides"] for j in final if j != i):
                errs.append(E("CONFLICT", i, c["id"]))
    # rule 5: settings
    out_settings = {}
    for i in final:
        sch = cat[i]["settings"]; given = chosen.get(i, {})
        vals = {k: v["default"] for k, v in sch.items()}
        for k, v in sorted(given.items()):
            if k not in sch or v not in sch[k]["options"]:
                errs.append(E("SETTING_INVALID", i, k))
            else:
                vals[k] = v
        out_settings[i] = vals
    for i in final:
        for c in cat[i]["constraints"]:
            if out_settings[i].get(c["setting"]) != c["equals"]:
                continue
            if "requiresFeature" in c and c["requiresFeature"] not in reason:
                errs.append(E("SETTING_CONSTRAINT", i, c["requiresFeature"]))
            if "forbidsFeature" in c and c["forbidsFeature"] in reason:
                errs.append(E("SETTING_CONSTRAINT", i, c["forbidsFeature"]))
    # rule 6: targets (empty blueprint targets = no check)
    for i in final:
        for t in sorted(bp["targets"]):
            if t not in cat[i]["targets"]:
                errs.append(E("TARGET_UNSUPPORTED", i, t))
    if errs:
        return fail(list({(e["code"], e["feature"], e["ref"]): e for e in errs}.values()))
    feats = [{"id": i, "reason": reason[i], "settings": dict(sorted(out_settings[i].items()))} for i in final]
    return {"ok": True, "features": feats,
            "added": [{"id": f["id"], "reason": f["reason"]} for f in feats if f["reason"] != "chosen"],
            "errors": [], "warnings": []}


def F(i, req=(), conflicts=(), provides=(), settings=None, constraints=(), targets=None):
    d = {"id": i, "requires": [{"id": r[0], "kind": r[1] if len(r) > 1 else "feature",
                                 "autoAdd": r[2] if len(r) > 2 else True} for r in req],
         "conflicts": [{"id": c[0], "kind": c[1]} for c in conflicts], "provides": list(provides),
         "settings": settings or {}, "constraints": list(constraints)}
    if targets: d["targets"] = targets
    return d


def BP(feats=(), choices=None, targets=(), template=None, sv=1):
    fl = [{"id": f, "settings": {}} if isinstance(f, str) else {"id": f[0], "settings": f[1]} for f in feats]
    return {"schema_version": sv, "features": fl, "capabilityChoices": choices or {},
            "targets": list(targets), "template": template}


def real_catalog():
    return [json.load(open(p)) for p in sorted(glob.glob(os.path.join(ROOT, "features/*/feature.manifest.json")))]


def build():
    V = []
    def add(id_, rule, desc, cat, bp, runs=1):
        V.append({"id": id_, "rule": rule, "description": desc, "group": "mini", "catalog": cat,
                  "input": bp, "runs": runs, "expect": resolve(cat, bp)})
    chain = [F("a", [("b",)]), F("b", [("c",)]), F("c", [("d",)]), F("d")]
    add("r1-ok-transitive-chain-3", 1, "a requires b requires c requires d: all auto-added, reason names the direct requirer", chain, BP(["a"]))
    add("r1-ok-autoadd-false-present", 1, "autoAdd=false but the requirement is chosen: ok", [F("a", [("b", "feature", False)]), F("b")], BP(["a", "b"]))
    add("r1-ok-nothing-to-add", 1, "requirement already chosen keeps reason chosen", [F("a", [("b",)]), F("b")], BP(["b", "a"]))
    add("r1-ok-first-requirer-wins", 1, "x required by both a and b: reason names the first requirer in breadth-first order from the sorted chosen ids", [F("a", [("x",)]), F("b", [("x",)]), F("x")], BP(["b", "a"]))
    add("r1-fail-transitive-requirement-blocked", 1, "the transitive chain a->b->c is auto-added, but c needs d with autoAdd=false: error is attributed to c", [F("a", [("b",)]), F("b", [("c",)]), F("c", [("d", "feature", False)]), F("d")], BP(["a"]))
    add("r2-fail-autoadd-false", 2, "autoAdd=false and requirement absent", [F("a", [("b", "feature", False)]), F("b")], BP(["a"]))
    add("r2-fail-requirement-not-in-catalog", 2, "autoAdd=true but the required id is not in the catalog", [F("a", [("ghost",)])], BP(["a"]))
    add("r2-fail-capability-no-provider", 2, "capability required, nobody provides it", [F("a", [("cap1", "capability")])], BP(["a"]))
    add("r2-fail-choice-not-a-provider", 2, "capabilityChoices names a feature that does not provide the capability", [F("a", [("cap1", "capability")]), F("p", provides=["cap1"]), F("q")], BP(["a"], {"cap1": "q"}))
    add("r2-fail-unknown-feature", 2, "blueprint names a feature absent from the catalog", [F("a")], BP(["a", "nope"]))
    add("r2-fail-unknown-choice", 2, "capabilityChoices names an unknown feature", [F("a")], BP(["a"], {"cap1": "nope"}))
    add("r2-ok-capability-single-provider", 2, "one provider: auto-added with reason capability:<cap>", [F("a", [("cap1", "capability")]), F("p", provides=["cap1"])], BP(["a"]))
    add("r3-ok-no-conflict", 3, "declared conflict but the other feature is absent", [F("a", conflicts=[("b", "feature")]), F("b")], BP(["a"]))
    add("r3-fail-direct-conflict", 3, "a conflicts with b, both chosen", [F("a", conflicts=[("b", "feature")]), F("b")], BP(["a", "b"]))
    add("r3-fail-conflict-added-by-requirement", 3, "conflict arises with an auto-added feature", [F("a", [("b",)], conflicts=[("c", "feature")]), F("b"), F("c")], BP(["a", "c"]))
    add("r3-fail-conflict-via-capability", 3, "a conflicts with capability cap1, p provides it", [F("a", conflicts=[("cap1", "capability")]), F("p", provides=["cap1"])], BP(["a", "p"]))
    add("r3-fail-both-sides-declare", 3, "both sides declare the conflict: one error per declaring feature", [F("a", conflicts=[("b", "feature")]), F("b", conflicts=[("a", "feature")])], BP(["a", "b"]))
    add("r4-ok-no-cycle-diamond", 4, "diamond is not a cycle", [F("a", [("b",), ("c",)]), F("b", [("d",)]), F("c", [("d",)]), F("d")], BP(["a"]))
    add("r4-fail-cycle-2", 4, "a requires b requires a", [F("a", [("b",)]), F("b", [("a",)])], BP(["a"]))
    add("r4-fail-cycle-3", 4, "a->b->c->a", [F("a", [("b",)]), F("b", [("c",)]), F("c", [("a",)])], BP(["c"]))
    add("r4-fail-cycle-behind-chain", 4, "root is not in the cycle: only cycle members are reported", [F("r", [("a",)]), F("a", [("b",)]), F("b", [("a",)])], BP(["r"]))
    cap2 = [F("a", [("cap1", "capability")]), F("p", provides=["cap1"]), F("q", provides=["cap1"])]
    add("r4-fail-ambiguous-provider", 4, "two providers, no choice", cap2, BP(["a"]))
    add("r4-ok-provider-by-choice", 4, "capabilityChoices resolves the ambiguity", cap2, BP(["a"], {"cap1": "q"}))
    add("r4-ok-provider-already-chosen", 4, "a provider is already chosen: nothing is added", cap2, BP(["a", "p"]))
    st = {"mode": {"options": ["x", "y"], "default": "x"}, "size": {"options": ["s", "m"], "default": "m"}}
    cs = [F("a", settings=st, constraints=[{"setting": "mode", "equals": "y", "requiresFeature": "b"}, {"setting": "size", "equals": "s", "forbidsFeature": "c"}]), F("b"), F("c")]
    add("r5-ok-default-filled", 5, "unset settings get their default", cs, BP(["a"]))
    add("r5-ok-explicit-value", 5, "explicit valid setting wins over default", cs, BP([("a", {"size": "s"})]))
    add("r5-fail-invalid-value", 5, "value not among options", cs, BP([("a", {"mode": "z"})]))
    add("r5-fail-unknown-setting", 5, "setting name not in the schema", cs, BP([("a", {"colour": "x"})]))
    add("r5-fail-constraint-requires", 5, "mode=y requires feature b, absent", cs, BP([("a", {"mode": "y"})]))
    add("r5-ok-constraint-requires-met", 5, "mode=y with b chosen", cs, BP([("a", {"mode": "y"}), "b"]))
    add("r5-fail-constraint-forbids", 5, "size=s forbids feature c, c chosen", cs, BP([("a", {"size": "s"}), "c"]))
    ct = [F("a", [("b",)], targets=["android", "web"]), F("b", targets=["android"]), F("c")]
    add("r6-ok-targets-supported", 6, "all features support the target", ct, BP(["c"], targets=["web", "ios"]))
    add("r6-ok-empty-targets-no-check", 6, "blueprint with no targets is not checked", ct, BP(["a"]))
    add("r6-ok-no-targets-supports-all", 6, "a feature that declares no targets supports every target", [F("n")], BP(["n"], targets=["android", "ios", "web", "desktop"]))
    add("r6-fail-unsupported-target", 6, "added feature b does not support web", ct, BP(["a"], targets=["web"]))
    add("r6-fail-multiple-targets", 6, "each unsupported (feature,target) pair is reported", ct, BP(["a"], targets=["android", "web", "ios"]))
    add("r7-ok-order-independent-a", 7, "input order a,b", [F("a", [("x",)]), F("b", [("x",)]), F("x")], BP(["a", "b"]))
    add("r7-ok-order-independent-b", 7, "same set, other order: identical output to r7-ok-order-independent-a", [F("a", [("x",)]), F("b", [("x",)]), F("x")], BP(["b", "a"]))
    add("r7-ok-same-input-twice", 7, "runner executes twice and both outputs equal expect", chain, BP(["a"]), runs=2)
    add("r7-fail-errors-sorted", 7, "several errors come out sorted by (code, feature, ref)", [F("z", [("m1", "feature", False)], conflicts=[("y", "feature")]), F("y", [("m2", "feature", False)]), F("m1"), F("m2")], BP(["z", "y"]))
    add("r7-ok-empty-blueprint", 7, "empty blueprint resolves to nothing", [F("a")], BP())
    add("r8-ok-template-ignored", 8, "template is carried, never branched on: same output as r8-ok-template-null", [F("a", [("b",)]), F("b")], BP(["a"], template={"id": "tpl-one", "version": 3}))
    add("r8-ok-template-null", 8, "template null", [F("a", [("b",)]), F("b")], BP(["a"]))
    add("r8-ok-template-other-name", 8, "a different template name, same result", [F("a", [("b",)]), F("b")], BP(["a"], template={"id": "anything-else", "version": 1}))
    add("r8-fail-schema-invalid-unknown-key", 8, "unknown top-level key is rejected, one error per key", [F("a")], {"schema_version": 1, "features": [], "capabilityChoices": {}, "targets": [], "template": None, "zeta": 1, "extra": True})
    add("r8-fail-schema-invalid-features-not-list", 8, "features is not a list", [F("a")], {"schema_version": 1, "features": {"id": "a"}, "capabilityChoices": {}, "targets": [], "template": None})
    add("r8-fail-schema-invalid-wrong-types", 8, "wrong-typed fields and a missing key, sorted by key", [F("a")], {"schema_version": 1, "features": [], "capabilityChoices": [], "targets": "web"})
    add("r8-fail-schema-invalid-version-type", 8, "schema_version of the wrong type (string)", [F("a")], BP(["a"], sv="1"))
    add("r8-fail-schema-invalid-feature-item", 8, "a features item that is not an object with a string id", [F("a")], {"schema_version": 1, "features": ["a"], "capabilityChoices": {}, "targets": [], "template": None})
    add("r8-fail-schema-too-new", 8, "schema_version 2 is rejected before anything else", [F("a")], BP(["a"], sv=2))
    # real catalog group (real manifests are the catalog)
    rc = real_catalog()
    def addr(id_, desc, bp, rule=1):
        V.append({"id": id_, "rule": rule, "description": desc, "group": "real-catalog",
                  "catalogSource": "features/*/feature.manifest.json", "input": bp, "runs": 1,
                  "expect": resolve(rc, bp)})
    addr("real-store-preset", "the supported store preset as the Phase 1 build chooses it (8 ids)",
         BP(["auth", "store_catalog", "store_cart", "store_payment", "store_orders", "store_favorites", "store_coupons", "store_support"], targets=["web"]))
    addr("real-store-minimal-orders", "only store_orders chosen: cart, catalog and auth are added",
         BP(["store_orders"], targets=["android", "web"]))
    addr("real-restaurant-preset", "restaurant preset",
         BP(["auth", "catalog", "cart", "orders", "favorites", "rating", "addresses", "coupons", "loyalty", "support"]))
    addr("real-bookings-from-reminders", "booking_reminders and booking_rating chosen: my_bookings is required_by:booking_rating (first in order), booking_flow by my_bookings, booking_catalog by booking_flow, auth by my_bookings",
         BP(["booking_reminders", "booking_rating"]))
    addr("real-blank-plus-support", "blank template contents plus store_support",
         BP(["auth", "profile", "settings", "notifications", "store_support"]))
    addr("real-fail-unsupported-target", "real manifests only support android and web: ios is rejected", BP(["store_cart"], targets=["ios"]), 6)
    addr("real-fail-bad-setting", "auth identifier_mode with a value outside its options", BP([("auth", {"identifier_mode": "fax"})]), 5)
    return {"schema_version": 1, "kind": "resolver-vectors", "blueprint_schema_version": 1,
            "error_codes": CODES, 
            "notes": ["Setting values are strings in v1 (e.g. \"5000\"), matching the manifest options and defaults; every real manifest declares string options (checked).",
                      "A feature that declares no targets supports every target (android, ios, web, desktop). An empty blueprint targets list means no target check.","Reason rule: an added feature gets required_by:<id> of the FIRST requirer in breadth-first order starting from the chosen ids sorted by id (capability:<cap> when added as a provider); a chosen feature always keeps reason chosen.",
                      "SCHEMA_INVALID: feature='', ref=<key>, one error per unknown top-level key, wrong-typed field or missing key, sorted. Checked after SCHEMA_TOO_NEW and before everything else.","Compared fields: ok, features[id,reason,settings], added[id,reason], errors[code,feature,ref]. warnings is always [] in v1. Messages are never compared.",
                      "Failing results carry ok=false, features=[], added=[]. SCHEMA_TOO_NEW carries feature='' and ref=<version>.",
                      "runs>1: execute the same input that many times; every output must equal expect.",
                      "group real-catalog: catalog is read from features/*/feature.manifest.json (requires, conflicts, provides, settings options/default, targets).",
                      "No vector and no Resolver code may branch on template.id."],
            "vectors": V}


if __name__ == "__main__":
    text = json.dumps(build(), ensure_ascii=False, indent=1) + "\n"
    if "--check" in sys.argv:
        sys.exit(0 if open(OUT).read() == text else (print("resolver-vectors.json is stale: run tools/gen_resolver_vectors.py") or 1))
    open(OUT, "w").write(text)
    print("wrote", OUT)
