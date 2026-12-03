#!/usr/bin/env bash
# FE-10: composes the store preset plus N random valid subsets of the store
# features and runs `flutter analyze` on the generated entry of each.
# Usage (repo root): [MATRIX_TEMPLATE=store] tools/composition_matrix.sh [subsets=5] [seed=$RANDOM]
# MATRIX_TEMPLATE picks the preset whose features are composed (default store).
# The seed is printed so a red run can be repeated. Always restores the tree.
# Exit 1 if any combination fails to compose or analyze.
set -u
cd "$(dirname "$0")/.."
n="${1:-5}"
seed="${2:-$RANDOM}"
RANDOM="$seed"
store=$(MATRIX_TEMPLATE="${MATRIX_TEMPLATE:-store}" python3 - <<'PY'
import json, os
d = json.load(open('docs/feature-dependencies.json'))['template_presets']
print(' '.join(sorted(k for k in d[os.environ['MATRIX_TEMPLATE']] if k not in ('auth', 'profile'))))
PY
)
read -r -a all <<<"$store"
restore() { git restore app/pubspec.yaml app/lib/generated app/lib/connectors/connectors.g.dart app/lib/connectors/core_choice.g.dart app/lib/host/feature_hooks.g.dart app/pubspec.lock 2>/dev/null; }
trap restore EXIT

combos=("PRESET|$(IFS=,; echo "${all[*]}")")
for ((i = 1; i <= n; i++)); do
  pick=()
  while [ ${#pick[@]} -eq 0 ]; do
    for f in "${all[@]}"; do ((RANDOM % 2)) && pick+=("$f"); done
  done
  combos+=("SUBSET$i|$(IFS=,; echo "${pick[*]}")")
done

echo "composition matrix (template=${MATRIX_TEMPLATE:-store}, seed=$seed, features: ${#all[@]})"
fail=0
rows=()
for c in "${combos[@]}"; do
  name="${c%%|*}"; feats="${c#*|}"
  restore
  if ! out=$(dart run tools/compose.dart --features "$feats" 2>&1); then
    rows+=("FAIL compose   $name [$feats] :: $(echo "$out" | tail -1)"); fail=1; continue
  fi
  ids=$(echo "$out" | sed 's/.*: //')
  if ! (cd app && flutter pub get >/tmp/cm_pub.txt 2>&1); then
    rows+=("FAIL pub get   $name [$feats] :: $(tail -1 /tmp/cm_pub.txt)"); fail=1; continue
  fi
  if res=$(cd app && flutter analyze lib/main_generated.dart lib/generated lib/host 2>&1); then
    rows+=("OK   analyze   $name -> $ids")
  else
    rows+=("FAIL analyze   $name -> $ids :: $(echo "$res" | grep -E 'error|issue' | head -3 | tr '\n' ' ')"); fail=1
  fi
done
printf '%s\n' "${rows[@]}"
total=${#combos[@]}
bad=$(printf '%s\n' "${rows[@]}" | grep -c '^FAIL' || true)
echo "summary: $((total - bad))/$total combinations OK"
exit $fail
