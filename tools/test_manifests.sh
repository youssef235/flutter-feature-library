#!/usr/bin/env bash
# Negative scenarios for tools/manifests.py: each tampered copy of the repo's
# manifest inputs MUST be rejected. Positive case first (the real tree passes).
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
fail=0
python3 "$here/tools/manifests.py" >/dev/null || { echo "real tree must pass"; exit 1; }

scenario() { # name, mutation (python snippet run in the copy)
  local tmp; tmp=$(mktemp -d)
  mkdir -p "$tmp/docs" "$tmp/features"
  cp "$here"/docs/feature*.json "$here"/docs/capabilities.json "$tmp/docs/"
  for d in "$here"/features/*/; do
    n=$(basename "$d"); mkdir -p "$tmp/features/$n"
    cp "$d"/pubspec.yaml "$d"/module.yaml "$d"/feature.manifest.json "$tmp/features/$n/"
  done
  (cd "$tmp" && python3 -c "$2")
  if python3 "$here/tools/manifests.py" --root "$tmp" >/dev/null 2>&1; then
    echo "NOT REJECTED: $1"; fail=1
  else
    echo "rejected as expected: $1"
  fi
  rm -rf "$tmp"
}

scenario "module.yaml edited by hand" \
 "p='features/store_cart/module.yaml'; t=open(p).read().replace('version: 0.1.0','version: 9.9.9'); open(p,'w').write(t)"
scenario "feature-dependencies.json edited by hand" \
 "p='docs/feature-dependencies.json'; t=open(p).read().replace('Store cart','Store cart X',1); open(p,'w').write(t)"
scenario "manifest setting changed without regenerating" \
 "import json; p='features/store_cart/feature.manifest.json'; m=json.load(open(p)); m['settings']['free_shipping_threshold']['default']='3000'; json.dump(m,open(p,'w'))"
scenario "manifest missing the admin block" \
 "import json; p='features/cart/feature.manifest.json'; m=json.load(open(p)); del m['admin']; json.dump(m,open(p,'w'))"
scenario "manifest with an unknown key" \
 "import json; p='features/cart/feature.manifest.json'; m=json.load(open(p)); m['colour']='red'; json.dump(m,open(p,'w'))"
scenario "manifest version not semver" \
 "import json; p='features/cart/feature.manifest.json'; m=json.load(open(p)); m['version']='1.0'; json.dump(m,open(p,'w'))"
scenario "requires an unknown feature" \
 "import json; p='features/cart/feature.manifest.json'; m=json.load(open(p)); m['requires'].append({'id':'ghost','kind':'feature','autoAdd':True,'basis':'code','why':'x'}); json.dump(m,open(p,'w'))"
scenario "admin action uses an undeclared permission" \
 "import json; p='features/store_orders/feature.manifest.json'; m=json.load(open(p)); m['admin']['actions'][0]['permission']='nope'; json.dump(m,open(p,'w'))"
scenario "admin transition to a status that is not an option" \
 "import json; p='features/store_orders/feature.manifest.json'; m=json.load(open(p)); m['admin']['actions'][0]['transitions']['PREPARING'].append('LOST'); json.dump(m,open(p,'w'))"
scenario "capability provided by two features" \
 "import json; p='features/cart/feature.manifest.json'; m=json.load(open(p)); m['provides'].append('store_cart'); json.dump(m,open(p,'w'))"
exit $fail
