#!/usr/bin/env bash
# Re-check a deployment later, when a new *.pages.dev hostname has its
# certificate: does what the deploy script's last barrier does, on demand.
# usage: tools/check_deploy.sh <url> <commit>
set -uo pipefail
URL="${1:?url}"; COMMIT="${2:?commit}"
BUILD="${3:-}"
live_body="$(curl -sS --max-time 20 "$URL/index.html" 2>/dev/null)"
live_ver="$(curl -sS --max-time 20 "$URL/version.txt" 2>/dev/null | tr -d '\r\n')"
if [ -z "$live_body" ]; then echo "UNREADABLE: no response from $URL"; exit 4; fi
if [ "$live_ver" != "$COMMIT" ]; then echo "MISMATCH: version.txt is '$live_ver', expected '$COMMIT'"; exit 3; fi
if [ -n "$BUILD" ] && [ -f "$BUILD/index.html" ]; then
  local_sum="$(sha256sum "$BUILD/index.html" | cut -d' ' -f1)"
  live_sum="$(printf '%s' "$live_body" | sha256sum | cut -d' ' -f1)"
  if [ "$local_sum" != "$live_sum" ]; then
    echo "MISMATCH: index.html sha256 local=$local_sum live=$live_sum"; exit 3
  fi
fi
echo "OK: $URL serves $COMMIT"
