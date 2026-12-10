#!/usr/bin/env bash
# The version check accepts a matching bundle and rejects every way a directory
# can stop being the build it claims to be.
set -euo pipefail
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
C="$(dirname "$0")/check_web_version.sh"

# A hashed bundle: main.dart.<hash>.js + precache_manifest.json + bootstrap.
hashed() { # <dir> <sha> <js body>
  local d="$1" sha="$2" body="$3"
  rm -rf "$d"; mkdir -p "$d/assets"
  printf 'console.log("bootstrap");load("main.dart.%s.js");' "$(printf '%s' "$body" | sha256sum | cut -c1-8)" > "$d/flutter_bootstrap.js"
  printf '%s' "$body" > "$d/main.dart.$(printf '%s' "$body" | sha256sum | cut -c1-8).js"
  local entry="main.dart.$(printf '%s' "$body" | sha256sum | cut -c1-8).js"
  python3 - "$d" "$entry" <<'PY'
import hashlib, json, os, sys
d, entry = sys.argv[1], sys.argv[2]
p = os.path.join(d, entry)
b = open(p, "rb").read()
json.dump({"version": 1, "entries": [
    {"url": entry, "hash": hashlib.sha256(b).hexdigest()[:8], "size": len(b), "urlHashed": True},
]}, open(os.path.join(d, "precache_manifest.json"), "w"))
PY
  printf '%s' "$sha" > "$d/version.txt"
}

# --- the dashboard bundle: no manifest, the sha lives inside main.dart.js
mkdir -p "$T/plain"
printf 'var a="abc1234";' > "$T/plain/main.dart.js"; printf 'abc1234' > "$T/plain/version.txt"
"$C" "$T/plain" abc1234 >/dev/null
if "$C" "$T/plain" def5678 >/dev/null 2>&1; then echo "accepted a wrong expected sha"; exit 1; fi
printf 'old0000' > "$T/plain/version.txt"
if "$C" "$T/plain" >/dev/null 2>&1; then echo "accepted a stale stamp"; exit 1; fi
rm "$T/plain/version.txt"
if "$C" "$T/plain" >/dev/null 2>&1; then echo "accepted a missing version.txt"; exit 1; fi
printf 'abc1234' > "$T/plain/version.txt"; printf 'var a="abc1234";var h="https://h.test";var p="/auth/login";' > "$T/plain/main.dart.js"
"$C" "$T/plain" abc1234 https://h.test >/dev/null
printf 'var a="abc1234";var p="/auth/login";' > "$T/plain/main.dart.js"
if "$C" "$T/plain" abc1234 https://h.test >/dev/null 2>&1; then echo "accepted a bundle without the backend host"; exit 1; fi
printf 'var a="abc1234";var h="https://h.test";' > "$T/plain/main.dart.js"
if "$C" "$T/plain" abc1234 https://h.test >/dev/null 2>&1; then echo "accepted a bundle without the platform sign-in path"; exit 1; fi

# --- the generated bundle: hashed entrypoint, integrity from the manifest
hashed "$T/gen" abc1234 'var h="https://h.test";var p="/auth/login";'
"$C" "$T/gen" abc1234 "" --bundle-only >/dev/null
"$C" "$T/gen" abc1234 https://h.test --bundle-only >/dev/null
if "$C" "$T/gen" abc1234 "" >/dev/null 2>&1; then echo "accepted a generated bundle in dashboard mode"; exit 1; fi
if "$C" "$T/gen" "" --bundle-only >/dev/null 2>&1; then echo "accepted --bundle-only with no expected sha"; exit 1; fi
if "$C" "$T/gen" def5678 "" --bundle-only >/dev/null 2>&1; then echo "accepted a generated bundle stamped with another commit"; exit 1; fi

# a file that no longer matches the manifest (two builds mixed in one dir)
hashed "$T/mixed" abc1234 'var h="https://h.test";var p="/auth/login";'
entry="$(ls "$T/mixed" | grep '^main\.dart\..*\.js$')"
printf 'var h="https://h.test";var p="/auth/login";/*tampered*/' > "$T/mixed/$entry"
if "$C" "$T/mixed" abc1234 "" --bundle-only >/dev/null 2>&1; then echo "accepted a file that no longer matches its manifest hash"; exit 1; fi

# a missing asset listed by the manifest
hashed "$T/gone" abc1234 'var h="https://h.test";var p="/auth/login";'
rm "$T/gone"/main.dart.*.js
if "$C" "$T/gone" abc1234 "" --bundle-only >/dev/null 2>&1; then echo "accepted a bundle with its entrypoint deleted"; exit 1; fi

# a bootstrap that loads yesterday's entrypoint
hashed "$T/stale" abc1234 'var h="https://h.test";var p="/auth/login";'
printf 'load("main.dart.deadbeef.js");' > "$T/stale/flutter_bootstrap.js"
if "$C" "$T/stale" abc1234 "" --bundle-only >/dev/null 2>&1; then echo "accepted a bootstrap pointing at another entrypoint"; exit 1; fi

echo "check_web_version tests OK"
