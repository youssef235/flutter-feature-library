#!/usr/bin/env python3
"""Validates docs/contracts/resolver-vectors.json (P2-C step 1) and bans
template-name branching in resolver code. No Resolver implementation here."""
import json, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
bad = []
def fail(m): bad.append(m)

p = os.path.join(ROOT, "docs/contracts/resolver-vectors.json")
d = json.load(open(p))
codes = set(d["error_codes"])
if d.get("schema_version") != 1 or d.get("blueprint_schema_version") != 1: fail("schema versions must be 1")
if len(codes) != 10: fail("error code list must have 10 codes")
V = d["vectors"]
ids = [v["id"] for v in V]
if len(ids) != len(set(ids)): fail("duplicate vector ids")
for v in V:
    ex, bp = v["expect"], v["input"]
    if "schema-invalid" not in v["id"] and set(bp) != {"schema_version", "features", "capabilityChoices", "targets", "template"}: fail(v["id"] + ": blueprint keys")
    if [f["id"] for f in ex["features"]] != sorted(f["id"] for f in ex["features"]): fail(v["id"] + ": features unsorted")
    keys = [(e["code"], e["feature"], e["ref"]) for e in ex["errors"]]
    if keys != sorted(keys) or len(keys) != len(set(keys)): fail(v["id"] + ": errors unsorted/duplicated")
    if any(c not in codes for c, _, _ in keys): fail(v["id"] + ": code outside closed list")
    if ex["ok"] != (not ex["errors"]): fail(v["id"] + ": ok/errors mismatch")
    if not ex["ok"] and (ex["features"] or ex["added"]): fail(v["id"] + ": failing result must be empty")
    for f in ex["features"]:
        if not re.fullmatch(r"chosen|required_by:.+|capability:.+", f["reason"]): fail(v["id"] + ": bad reason")
    if "template" in json.dumps(v.get("catalog", [])) : fail(v["id"] + ": catalog mentions template")
# coverage
for r in range(1, 9):
    for ok in (True, False):
        if not any(v["rule"] == r and v["expect"]["ok"] == ok for v in V): fail("rule %d lacks %s vector" % (r, "ok" if ok else "failing"))
for c in codes:
    if not any(e["code"] == c for v in V for e in v["expect"]["errors"]): fail("code %s never expected" % c)
def has(f): return any(f(v) for v in V)
cats = lambda v: v.get("catalog", [])
reqs = lambda v: [r for m in cats(v) for r in m["requires"]]
if not has(lambda v: any(r["autoAdd"] for r in reqs(v))) or not has(lambda v: any(not r["autoAdd"] for r in reqs(v))): fail("autoAdd true and false")
if not has(lambda v: v["expect"]["ok"] and sum(1 for f in v["expect"]["features"] if f["reason"].startswith("required_by")) >= 3): fail("transitive chain of 3")
if not has(lambda v: any(e["code"] == "CONFLICT" for e in v["expect"]["errors"]) and any(c["kind"] == "capability" for m in cats(v) for c in m["conflicts"])): fail("conflict via capability")
cyc = lambda n: has(lambda v: sum(1 for e in v["expect"]["errors"] if e["code"] == "CYCLE") == n)
if not cyc(2) or not cyc(3): fail("cycle of 2 and 3")
if not has(lambda v: v["expect"]["ok"] and v["input"]["capabilityChoices"] and any(f["reason"].startswith("capability:") for f in v["expect"]["features"])): fail("provider via capabilityChoices")
if not has(lambda v: v["expect"]["ok"] and v["input"]["features"] and any(s for f in v["expect"]["features"] for s in f["settings"].values())): fail("default filled")
if not has(lambda v: v["runs"] >= 2): fail("same input twice")
if not has(lambda v: not v["input"]["features"] and v["expect"]["ok"]): fail("empty blueprint")
if any(v["expect"]["warnings"] for v in V): fail("warnings are not part of the contract")
if not has(lambda v: any(e["code"]=="SCHEMA_INVALID" for e in v["expect"]["errors"])): fail("SCHEMA_INVALID vectors")
if sum(1 for v in V if v["group"] == "real-catalog") < 4: fail("real-catalog group needs store preset + 3 combinations")
if not has(lambda v: v["id"] == "real-store-preset"): fail("real-store-preset missing")
import hashlib
sums = dict(l.split("  ", 1)[::-1] for l in open(os.path.join(ROOT, "docs/contracts/SHA256SUMS")).read().split("\n") if l)
if sums.get("resolver-vectors.json") != hashlib.sha256(open(p, "rb").read()).hexdigest(): fail("SHA256SUMS entry for resolver-vectors.json does not match the file: regenerate vectors + sha in both repos")
# real-catalog drift guard: combined sha of the manifests the real-catalog
# vectors were generated from. Listing = sha256sum-style lines sorted by path;
# combined = sha256 of that listing text.
import glob
def real_catalog_listing():
    rows = []
    for mp in sorted(glob.glob(os.path.join(ROOT, "features/*/feature.manifest.json"))):
        rows.append("%s  %s" % (hashlib.sha256(open(mp, "rb").read()).hexdigest(), os.path.relpath(mp, ROOT)))
    return "\n".join(rows) + "\n"
listing = real_catalog_listing()
combined = hashlib.sha256(listing.encode()).hexdigest()
if "--write-real-catalog-sha" in sys.argv:
    open(os.path.join(ROOT, "docs/contracts/real-catalog.sha"), "w").write(combined + "\n" + listing)
    print("wrote docs/contracts/real-catalog.sha", combined)
rp = os.path.join(ROOT, "docs/contracts/real-catalog.sha")
if not os.path.exists(rp) or open(rp).read().split("\n", 1)[0] != combined:
    fail("real-catalog drift: the manifests changed. Regenerate real-catalog.json in the backend repo + regenerate real-catalog vectors (new vectors sha = Architect decision), then run tools/check_resolver_vectors.py --write-real-catalog-sha")
# generated file is current
if subprocess.call([sys.executable, os.path.join(ROOT, "tools/gen_resolver_vectors.py"), "--check"]) != 0: fail("stale vectors: regenerate vectors + sha in both repos (python3 tools/gen_resolver_vectors.py, update docs/contracts/SHA256SUMS; real-catalog vectors drift when manifests change)")
# template-name ban: nothing that resolves may branch on template.id
pat = re.compile(r"template(\?|!)?(\.|\[['\"])id|\btemplateId\b|\.template\[['\"]id")
for base in ("core", "app/lib", "tools"):
    for dp, _, fs in os.walk(os.path.join(ROOT, base)):
        if "/build" in dp or "/.dart_tool" in dp: continue
        for f in fs:
            if not f.endswith((".dart", ".py", ".sh")) or f in ("check_resolver_vectors.py", "gen_resolver_vectors.py"): continue
            path = os.path.join(dp, f)
            if re.search(r"resolv", path, re.I) or os.path.relpath(path, ROOT) in ("tools/compose.dart", "app/lib/component_requires.dart"):
                for i, line in enumerate(open(path, errors="ignore"), 1):
                    if pat.search(line): fail("template-name branching %s:%d" % (os.path.relpath(path, ROOT), i))
if bad:
    print("RESOLVER VECTORS CHECK FAILED"); [print(" -", b) for b in bad]; sys.exit(1)
print("resolver vectors OK: %d vectors" % len(V))
