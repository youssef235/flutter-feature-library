#!/usr/bin/env bash
# The baseline gate for the web work, in one command.
#
#   tools/check_baseline.sh
#
# It fails if any of these fails:
#   1. the import rules (a feature reaching the app, the site or a browser library)
#   2. the generated web build's auth-mode guard (customers sign into the app's
#      own pool, never the platform's)
#   3. the source-export snapshot (three demo apps, hashed file by file)
#   4. the app goldens (six screens of the composed store app, byte for byte)
#
# Run it before and after every stage: the point of the stage is that nothing
# above changed. --full also runs the repo's own rule suite (tools/check_rules.sh).
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
FLUTTER="${FLUTTER_BIN:-$(command -v flutter || echo "$HOME/flutter/bin/flutter")}"
# export_source.py needs `dart`, which ships beside flutter.
export PATH="$(dirname "$FLUTTER"):$PATH"
fail=0

echo "== 1/4 import rules"
python3 tools/check_import_rules.py || fail=1

echo "== 2/4 generated web build guard"
bash tools/test_web_generated_guard.sh || fail=1

echo "== 3/4 source snapshot (store, restaurant, bookings)"
python3 tools/source_snapshot.py --check || fail=1

echo "== 4/4 app goldens"
if [ -x "$FLUTTER" ] || command -v "$FLUTTER" >/dev/null 2>&1; then
  ( cd app && "$FLUTTER" test test/goldens ) || fail=1
else
  echo "SKIP app goldens: flutter not found (set FLUTTER_BIN)"
  fail=1
fi

if [ "${1:-}" = "--full" ]; then
  echo "== 5/5 repo rules"
  tools/check_rules.sh || fail=1
fi

if [ "$fail" -ne 0 ]; then
  echo "BASELINE FAILED"
  exit 1
fi
echo "BASELINE OK"
