#!/usr/bin/env bash
# The version check accepts a matching bundle and rejects a stale stamp.
set -euo pipefail
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
C="$(dirname "$0")/check_web_version.sh"
printf 'var a="abc1234";' > "$T/main.dart.js"; printf 'abc1234' > "$T/version.txt"
"$C" "$T" abc1234 >/dev/null
if "$C" "$T" def5678 >/dev/null 2>&1; then echo "accepted a wrong expected sha"; exit 1; fi
printf 'old0000' > "$T/version.txt"
if "$C" "$T" >/dev/null 2>&1; then echo "accepted a stale stamp"; exit 1; fi
rm "$T/version.txt"
if "$C" "$T" >/dev/null 2>&1; then echo "accepted a missing version.txt"; exit 1; fi
echo "check_web_version tests OK"
