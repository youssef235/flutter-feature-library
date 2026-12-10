#!/usr/bin/env bash
# Usage: tools/check_web_version.sh <web dir> [expected sha] [backend host] [--bundle-only]
#
# A web bundle is publishable only if the directory is the build of the commit
# it claims to be:
#
#   1. version.txt exists and (when given) equals the expected sha.
#   2. precache_manifest.json exists, names a content-hashed entrypoint
#      (main.dart.<hash>.js), and every entry it lists is on disk with the size
#      and hash the manifest records. A directory assembled from two builds
#      fails here.
#   3. flutter_bootstrap.js loads exactly that entrypoint, so a stale bootstrap
#      cannot point at yesterday's JS.
#   4. --bundle-only (the generated apps): no more version checks. Their bundle
#      does not carry APP_VERSION — nothing in it reads the constant, so dart2js
#      drops it and the old "the sha is inside main.dart.js" grep could never
#      pass. In this mode the expected sha is required, because version.txt is
#      then the only thing tying the directory to a commit.
#      Without the flag (the dashboard, which does read bundleVersion): the sha
#      must appear inside the entrypoint.
#   5. With a backend host: the host and the platform sign-in path are baked
#      into the entrypoint. Without API_BASE_URL the login form uses the
#      customer-app auth and shows "Wrong credentials" (fee82c4 incident).
set -euo pipefail
DIR="${1:?web dir}"; WANT="${2:-}"; HOST="${3:-}"; MODE="${4:-}"
BUNDLE_ONLY=0
[ "$MODE" = "--bundle-only" ] && BUNDLE_ONLY=1

V="$(cat "$DIR/version.txt" 2>/dev/null || true)"
[ -n "$V" ] || { echo "no version.txt in $DIR"; exit 1; }
[ -z "$WANT" ] || [ "$V" = "$WANT" ] || { echo "version.txt=$V but expected $WANT"; exit 1; }
if [ "$BUNDLE_ONLY" = 1 ] && [ -z "$WANT" ]; then
  echo "refusing --bundle-only without an expected sha: version.txt would be the only stamp, unchecked"; exit 1
fi

MANIFEST="$DIR/precache_manifest.json"
if [ ! -f "$MANIFEST" ]; then
  # A build without --web-content-hash (the dashboard's own bundle today): no
  # manifest and no hashed names, so there is no integrity record to read. The
  # runtime version constant is then the only proof, so it is required.
  [ "$BUNDLE_ONLY" = 0 ] || { echo "no precache_manifest.json in $DIR: --bundle-only needs the hashed build"; exit 1; }
  [ -f "$DIR/main.dart.js" ] || { echo "no main.dart.js and no precache_manifest.json in $DIR"; exit 1; }
  grep -q -- "$V" "$DIR/main.dart.js" || { echo "version.txt=$V is not the APP_VERSION inside main.dart.js (stale stamp or a build without --dart-define APP_VERSION)"; exit 1; }
  echo "web version OK: $V (main.dart.js, no content hash: integrity unchecked)"
  if [ -n "$HOST" ]; then
    grep -qF -- "$HOST" "$DIR/main.dart.js" || { echo "API_BASE_URL $HOST is not baked into main.dart.js"; exit 1; }
    grep -qF -- "/auth/login" "$DIR/main.dart.js" || { echo "platform sign-in path /auth/login missing from main.dart.js"; exit 1; }
    echo "web host OK: $HOST"
  fi
  exit 0
fi

# The entrypoint and every listed file must be present, at the size and hash the
# manifest records. python3 is already a build dependency (preset_info.py).
ENTRY="$(python3 - "$DIR" <<'PY'
import hashlib, json, os, re, sys
d = sys.argv[1]
man = json.load(open(os.path.join(d, "precache_manifest.json")))
bad = []
entry = None
for e in man.get("entries", []):
    url = e["url"]
    path = os.path.join(d, url)
    if not os.path.isfile(path):
        bad.append(f"{url}: missing")
        continue
    size = os.path.getsize(path)
    if size != e["size"]:
        bad.append(f"{url}: size {size} != manifest {e['size']}")
        continue
    h = hashlib.sha256(open(path, "rb").read()).hexdigest()[:8]
    if e.get("urlHashed") and e["hash"] != h:
        bad.append(f"{url}: sha {h} != manifest {e['hash']}")
        continue
    if re.fullmatch(r"main\.dart\.[0-9a-f]+\.js", url):
        entry = url
print("\n".join(bad))
if not entry:
    sys.exit("no content-hashed entrypoint (main.dart.<hash>.js) in the manifest")
print("ENTRY=" + entry)
PY
)"
echo "$ENTRY" | grep -v '^ENTRY=' | grep -q . && { echo "$ENTRY"; exit 1; }
ENTRY="${ENTRY##*ENTRY=}"
[ -f "$DIR/$ENTRY" ] || { echo "manifest entrypoint $ENTRY is not on disk"; exit 1; }

# The loader may be started from flutter_bootstrap.js (Flutter's default) or
# from index.html (custom initialization, which is where fontFallbackBaseUrl is
# set). The entrypoint has to be named in whichever of the two loads it.
if ! grep -qF -- "$ENTRY" "$DIR/flutter_bootstrap.js" 2>/dev/null \
   && ! grep -qF -- "$ENTRY" "$DIR/index.html" 2>/dev/null; then
  echo "neither flutter_bootstrap.js nor index.html loads $ENTRY (stale shell)"; exit 1
fi

if [ "$BUNDLE_ONLY" = 0 ]; then
  grep -q -- "$V" "$DIR/$ENTRY" \
    || { echo "version.txt=$V is not the APP_VERSION inside $ENTRY (stale stamp or a build without --dart-define APP_VERSION)"; exit 1; }
fi

echo "web version OK: $V ($ENTRY)"

if [ -n "$HOST" ]; then
  grep -qF -- "$HOST" "$DIR/$ENTRY" || { echo "API_BASE_URL $HOST is not baked into $ENTRY"; exit 1; }
  grep -qF -- "/auth/login" "$DIR/$ENTRY" || { echo "platform sign-in path /auth/login missing from $ENTRY"; exit 1; }
  echo "web host OK: $HOST"
fi
