#!/usr/bin/env python3
"""check_zip accepts a clean export and catches each kind of break (no false positives, no misses)."""
import io, json, os, sys, zipfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from verify_triple_match import check_zip

ALL = ["auth", "catalog", "cart", "profile"]
FACT = {k: {} for k in ALL}


def make(ids=("auth", "catalog"), pub_extra="", files=None, features=("catalog",), template="store"):
    b = io.BytesIO()
    with zipfile.ZipFile(b, "w") as z:
        for i in ids:
            z.writestr("features/%s/lib/%s.dart" % (i, i), "// %s\nclass X {}\n" % i)
        z.writestr("app/pubspec.yaml", "dependencies:\n" + "".join("  feature_%s:\n    path: ../features/%s\n" % (i, i) for i in ids) + pub_extra)
        z.writestr("app/lib/main.dart", "import 'package:feature_auth/a.dart';\nconst profile = 'a word, not a package';\n")
        z.writestr("blueprint.json", json.dumps({"settings": {"template": template, "features": list(features)}}))
        for n, t in (files or {}).items():
            z.writestr(n, t)
    return zipfile.ZipFile(io.BytesIO(b.getvalue()))


def run(z, ids=("auth", "catalog")):
    return check_zip(z, list(ids), ["catalog"], "store", ALL, FACT)


assert run(make()) == [], "clean export flagged (false positive, incl. a plain word that equals a feature id)"
assert any("package folders" in p for p in run(make(ids=("auth", "catalog", "cart")))), "extra package folder missed"
assert any("pubspec" in p for p in run(make(pub_extra="  feature_cart:\n    path: x\n"))), "extra pubspec line missed"
assert any("imports unpicked" in p for p in run(make(files={"app/lib/x.dart": "import 'package:feature_cart/c.dart';"}))), "unpicked import in app missed"
assert any("rule 11" in p for p in run(make(files={"features/catalog/lib/y.dart": "import 'package:feature_cart/c.dart';"}))), "feature-to-feature import missed"
assert any("mentions the unpicked" in p for p in run(make(files={"app/lib/z.dart": "// uses feature_profile here"}))), "mention of unpicked package missed"
assert any("blueprint template" in p for p in run(make(template="restaurant"))), "wrong template missed"
assert any("blueprint features" in p for p in run(make(features=("cart",)))), "wrong blueprint features missed"
print("verify_triple_match tests OK")
