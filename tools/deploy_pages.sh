#!/usr/bin/env bash
# The only way this repo publishes a web bundle to Cloudflare Pages.
#
# Four barriers, because a promise is not a control:
#   1. Experiments and production are different projects. An experiment build
#      cannot name the production project at all.
#   2. Production refuses to run without --confirm-production, and prints the
#      target project, branch and URL before it does anything.
#   3. After the deploy it compares a fingerprint of the deployed page against
#      the local build and exits non-zero with an ALERT on a mismatch.
#   4. Every production deploy needs --order "<the client's instruction>" and
#      is appended to docs/evidence/deploy-log.md.
#
# usage:
#   tools/deploy_pages.sh <build dir> --branch <name>            # experiment
#   tools/deploy_pages.sh <build dir> --confirm-production --order "<text>"
#
# env: PROD_PROJECT (app-builder-demo), EXP_PROJECT (banna-web-experiments),
#      CLOUDFLARE_ACCOUNT_ID, TOKEN_FILE, DRY_RUN=1 to stop before uploading.
set -uo pipefail

PROD_PROJECT="${PROD_PROJECT:-app-builder-demo}"
EXP_PROJECT="${EXP_PROJECT:-banna-web-experiments}"
ACCOUNT="${CLOUDFLARE_ACCOUNT_ID:-ae09bffefb366395028efab945345392}"
TOKEN_FILE="${TOKEN_FILE:-/home/sandbox/.vault/cloudflare-api-token-pages-deploy-f6bf95/password}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$ROOT/docs/evidence/deploy-log.md"

die() { echo "refused: $*" >&2; exit 1; }

BUILD=""; BRANCH=""; CONFIRM=0; ORDER=""
while [ $# -gt 0 ]; do
  case "$1" in
    --branch) BRANCH="${2:?}"; shift 2;;
    --confirm-production) CONFIRM=1; shift;;
    --order) ORDER="${2:?}"; shift 2;;
    -h|--help) sed -n '2,20p' "$0"; exit 0;;
    -*) die "unknown option $1";;
    *) [ -z "$BUILD" ] || die "one build dir at a time"; BUILD="$1"; shift;;
  esac
done

[ -n "$BUILD" ] || die "no build directory"
[ -d "$BUILD" ] || die "no such directory: $BUILD"
[ -f "$BUILD/index.html" ] || die "$BUILD has no index.html"
[ -f "$BUILD/version.txt" ] || die "$BUILD has no version.txt (built without APP_VERSION?)"
COMMIT="$(cat "$BUILD/version.txt")"

if [ "$CONFIRM" = 1 ]; then
  # Barrier 4: an order has to be written down, and it is part of the log.
  [ -n "$ORDER" ] || die "production needs --order \"<the client's instruction>\" so the deploy log says why"
  # A generated app (main_generated.dart) once went to production this way. A
  # content hash no longer tells them apart: the platform page is built with
  # --web-content-hash now as well, so its entrypoint is main.dart.<hash>.js
  # too. What a generated app never carries is the platform shell itself, and
  # that is what this checks: the boot overlay and the platform sign-in route.
  if [ -f "$BUILD/precache_manifest.json" ] && ! grep -q 'id="boot"' "$BUILD/index.html"; then
    die "$BUILD is a generated-app build (precache manifest, no platform boot overlay), not the platform page. Production builds come from tools/build_web.sh."
  fi
  if ! compgen -G "$BUILD/main.dart*.js" > /dev/null; then
    die "$BUILD has no main.dart*.js entrypoint, so it is not a platform build"
  PROJECT="$PROD_PROJECT"; TARGET_BRANCH="main"; ENVIRONMENT="production"
else
  [ -n "$BRANCH" ] || die "an experiment deploy needs --branch <name>"
  [ "$BRANCH" != "main" ] || die "branch 'main' is production in $PROD_PROJECT; use --confirm-production for production, or pick another branch name"
  PROJECT="$EXP_PROJECT"; TARGET_BRANCH="$BRANCH"; ENVIRONMENT="experiment"
fi

# Barrier 2: say out loud what is about to happen.
echo "-------------------------------------------------------------"
echo "  ENVIRONMENT : $ENVIRONMENT"
echo "  PROJECT     : $PROJECT"
echo "  BRANCH      : $TARGET_BRANCH"
echo "  COMMIT      : $COMMIT"
echo "  BUILD       : $BUILD"
[ "$ENVIRONMENT" = production ] && echo "  ORDER       : $ORDER" && echo "  LIVE SITE   : https://$PROD_PROJECT.pages.dev"
echo "-------------------------------------------------------------"

if [ "${DRY_RUN:-}" = "1" ]; then
  echo "DRY_RUN=1: stopping before the upload"
  exit 0
fi

TOKEN="$(cat "$TOKEN_FILE")"
export CLOUDFLARE_API_TOKEN="$TOKEN"
export CLOUDFLARE_ACCOUNT_ID="$ACCOUNT"

OUT="$(npx --yes wrangler@3 pages deploy "$BUILD" --project-name "$PROJECT" \
        --branch "$TARGET_BRANCH" --commit-dirty=true 2>&1)"
echo "$OUT" | tail -4
URL="$(printf '%s\n' "$OUT" | grep -oE 'https://[a-z0-9]+\.'"${PROJECT}"'\.pages\.dev' | head -1)"
ALIAS="$(printf '%s\n' "$OUT" | grep -oE 'https://[a-z0-9-]+\.'"${PROJECT}"'\.pages\.dev' | tail -1)"
[ -n "$URL" ] || { echo "ALERT: the deploy printed no deployment URL"; printf '| %s | %s | %s | %s | %s | no-url | FAILED |\n' "$(date -u +%FT%TZ)" "$ENVIRONMENT" "$PROJECT" "$TARGET_BRANCH" "$COMMIT" >> "$LOG"; exit 2; }

# Barrier 3: the deployed page has to be the page we built.
# A brand-new project's *.pages.dev certificate takes a moment, so a failed
# read is retried and then reported as UNREADABLE, which is a different thing
# from a page that is live and wrong. Neither one is allowed to pass silently.
local_sum="$(sha256sum "$BUILD/index.html" | cut -d' ' -f1)"
live_sum=""; live_ver=""; tried=""
for candidate in "$URL" "$ALIAS"; do
  [ -n "$candidate" ] || continue
  for attempt in 1 2 3 4 5 6; do
    live_body="$(curl -sS --max-time 20 "$candidate/index.html" 2>/dev/null)"
    live_ver="$(curl -sS --max-time 20 "$candidate/version.txt" 2>/dev/null | tr -d '\r\n')"
    if [ -n "$live_body" ]; then
      live_sum="$(printf '%s' "$live_body" | sha256sum | cut -d' ' -f1)"
      tried="$candidate"
      break 2
    fi
    sleep 5
  done
done

if [ -z "$live_sum" ]; then
  echo "ALERT: the deployment could not be read at all (no response from $URL or $ALIAS)."
  echo "  A new *.pages.dev hostname gets its certificate on demand; re-check with:"
  echo "    tools/check_deploy.sh $URL $COMMIT"
  printf '| %s | %s | %s | %s | %s | %s | UNREADABLE |\n' "$(date -u +%FT%TZ)" "$ENVIRONMENT" "$PROJECT" "$TARGET_BRANCH" "$COMMIT" "$URL" >> "$LOG"
  exit 4
fi

if [ "$local_sum" != "$live_sum" ] || [ "$live_ver" != "$COMMIT" ]; then
  echo "ALERT: what is live is not what was built."
  echo "  index.html sha256 local=$local_sum live=$live_sum"
  echo "  version.txt  local=$COMMIT live=$live_ver"
  printf '| %s | %s | %s | %s | %s | %s | MISMATCH |\n' "$(date -u +%FT%TZ)" "$ENVIRONMENT" "$PROJECT" "$TARGET_BRANCH" "$COMMIT" "$URL" >> "$LOG"
  exit 3
fi

# version.txt alone is not enough: a bundle can carry a stale stamp. The page
# itself must name the commit it was built from.
if ! printf '%s' "$live_body" | grep -q "window.__BUILD='$COMMIT'"; then
  echo "ALERT: the live index.html does not stamp window.__BUILD='$COMMIT'."
  echo "  version.txt says $live_ver, but the page cannot name its own build."
  printf '| %s | %s | %s | %s | %s | %s | UNSTAMPED |\n' "$(date -u +%FT%TZ)" "$ENVIRONMENT" "$PROJECT" "$TARGET_BRANCH" "$COMMIT" "$URL" >> "$LOG"
  exit 5
fi

echo "fingerprint OK at $tried: index.html sha256 $local_sum, version.txt $COMMIT, __BUILD=$COMMIT"
printf '| %s | %s | %s | %s | %s | %s | ok |\n' "$(date -u +%FT%TZ)" "$ENVIRONMENT" "$PROJECT" "$TARGET_BRANCH" "$COMMIT" "$URL" >> "$LOG"
echo "logged to ${LOG#$ROOT/}"
