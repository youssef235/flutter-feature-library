#!/usr/bin/env python3
"""Export-side composition verification (report only: it never fixes anything).

The wizard == compose == preview part is app/test/composition_closure_test.dart (runs with
the app tests). This script takes the other side: for every composed template
(docs/composition-supported.json) and a set of feature combinations it builds the real
source export (tools/export_source.py) and checks that:
  1. the exported source carries exactly the features compose resolves for that selection
     (package folders, pubspec, blueprint);
  2. the exported source holds only those features: package folders, pubspec lines,
     `package:feature_*` imports anywhere in app/ and features/, and any mention of an
     unpicked feature id in app/ code or pubspec;
  3. no feature imports another feature (rule 11);
  4. every feature goes through the same mechanism (factory table, manifest, module.yaml).

Run from the repo root with dart, flutter and python3 on PATH:
  python3 tools/verify_triple_match.py [--out /tmp/triple.json] [--only store]
Exit 1 when any check fails; the JSON holds every row.
"""
import argparse, json, os, random, re, subprocess, sys, tempfile, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXTRAS = ["settings", "theme_mode", "notifications", "profile"]


def load(p):
    return json.load(open(os.path.join(ROOT, p), encoding="utf-8"))


def combos_for(template, comps):
    """Deterministic combinations for one template."""
    feats = [c for c in comps if c != "auth"]
    allf = sorted(set(comps) | set(EXTRAS))
    out = {"all": allf, "template-only": sorted(set(comps)), "minimal": ["auth", feats[0]] if feats else ["auth"]}
    for f in sorted(set(feats) | set(EXTRAS)):
        out["single:" + f] = [f]
    rnd = random.Random("verify-" + template)
    pool = sorted(set(feats) | set(EXTRAS))
    for i in range(3):
        k = rnd.randint(2, max(2, len(pool) // 2))
        out["mixed%d" % (i + 1)] = sorted(rnd.sample(pool, k))
    return out


def compose_ids(features, template):
    r = subprocess.run(["dart", "run", "tools/compose.dart", "--features", ",".join(features), "--template", template, "--print"], cwd=ROOT, capture_output=True, text=True)
    return None if r.returncode else [x for x in r.stdout.strip().split(",") if x]


def feature_imports(text):
    return set(re.findall(r"package:feature_([a-z0-9_]+)/", text))


def strip_root(names):
    """The export sits under one folder; drop it so the checks read the paths
    the project itself uses."""
    roots = {n.split("/", 1)[0] for n in names}
    if len(roots) == 1 and all("/" in n for n in names):
        p = roots.pop() + "/"
        return [n[len(p):] for n in names]
    return list(names)


def check_zip(z, ids, feats, t, all_features, factories):
    """Every problem found in one exported source zip. [] means clean."""
    P = []
    names = strip_root(z.namelist())
    dirs = {n.split("/")[1] for n in names if n.startswith("features/") and n.count("/") >= 2}
    if dirs != set(ids):
        P.append("package folders %s != resolved %s" % (sorted(dirs), sorted(ids)))
    pub = z.read("app/pubspec.yaml").decode()
    decl = set(re.findall(r"^\s+feature_([a-z0-9_]+):", pub, re.M))
    if decl != set(ids):
        P.append("pubspec declares %s" % sorted(decl ^ set(ids)))
    unpicked = set(all_features) - set(ids)
    code = {n: z.read(n).decode("utf-8", "ignore") for n in names if n.endswith((".dart", ".yaml")) and n.startswith(("app/", "features/"))}
    for n, text in code.items():
        if n.endswith(".dart"):
            imp = feature_imports(text)
            if n.startswith("app/") and imp - set(ids):
                P.append("%s imports unpicked %s" % (n, sorted(imp - set(ids))))
            if n.startswith("features/"):
                own = n.split("/")[1]
                cross = imp - {own}
                if cross:
                    P.append("rule 11: %s imports %s" % (n, sorted(cross)))
    for n, text in code.items():
        if n.startswith("app/"):
            for u in unpicked:
                if re.search(r"(?<![A-Za-z0-9_])" + re.escape("feature_" + u) + r"(?![A-Za-z0-9_])", text):
                    P.append("%s mentions the unpicked package feature_%s" % (n, u))
    bp = json.loads(z.read("blueprint.json"))
    if sorted(bp["settings"]["features"]) != sorted(feats) and sorted(bp["settings"]["features"]) != sorted(ids):
        P.append("blueprint features %s" % bp["settings"]["features"])
    if bp["settings"]["template"] != t:
        P.append("blueprint template %s" % bp["settings"]["template"])
    for i in ids:
        if i not in factories:
            P.append("feature %s not in the factory table" % i)

    return P


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="")
    ap.add_argument("--only", default="")
    a = ap.parse_args()
    supported = load("docs/composition-supported.json")
    presets = load("docs/feature-dependencies.json")["template_presets"]
    all_features = sorted(d for d in os.listdir(os.path.join(ROOT, "features")) if os.path.isdir(os.path.join(ROOT, "features", d)))
    tmp = tempfile.mkdtemp()
    plan = {t: combos_for(t, sorted(presets[t])) for t in supported if not a.only or t == a.only}
    pj = os.path.join(tmp, "plan.json")
    json.dump(plan, open(pj, "w"))
    factories = load("docs/feature-factories.json")["features"]
    rows, fails = [], 0
    for t, cs in plan.items():
        for name, feats in cs.items():
            row = {"template": t, "combo": name, "picked": feats, "problems": []}
            P = row["problems"]
            zp = os.path.join(tmp, "x.zip")
            r = subprocess.run([sys.executable, "tools/export_source.py", "--template", t, "--app-id", "a", "--app-name", "X", "--features", ",".join(feats), "--out", zp], cwd=ROOT, capture_output=True, text=True)
            if r.returncode:
                P.append("export failed: " + (r.stderr.strip().splitlines() or ["?"])[-1][:140])
                rows.append(row); fails += 1; continue
            ids = compose_ids(feats, t) or []
            z = zipfile.ZipFile(zp)
            P.extend(check_zip(z, ids, feats, t, all_features, factories))
            row["ok"] = not P
            fails += 0 if row["ok"] else 1
            rows.append(row)
    uniform = []
    for f in all_features:
        d = os.path.join(ROOT, "features", f)
        miss = [x for x in ("module.yaml", "feature.manifest.json", "pubspec.yaml") if not os.path.exists(os.path.join(d, x))]
        if f not in factories and f != "admin":  # admin is platform-internal on purpose
            miss.append("factory-table entry")
        uniform.append({"feature": f, "missing": miss})
    res = {"rows": rows, "uniformity": uniform, "fail_rows": fails, "rows_total": len(rows)}
    if a.out:
        json.dump(res, open(os.path.join(ROOT, a.out), "w"), ensure_ascii=False, indent=1)
    for r in rows:
        if r.get("problems"):
            print("FAIL", r["template"], r["combo"], r["problems"][:3])
    for u in uniform:
        if u["missing"]:
            print("UNIFORMITY", u["feature"], u["missing"])
    print("rows", len(rows), "failed", fails)
    sys.exit(1 if fails or any(u["missing"] for u in uniform) else 0)


if __name__ == "__main__":
    main()
