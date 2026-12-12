#!/usr/bin/env bash
# A workflow input that carries a credential (the build's upload URL, the
# one-time signing URL) must never reach a step's env block: the runner
# prints every step's env into the job log, and this repo is public.
# Those inputs are read from $GITHUB_EVENT_PATH inside the script and masked.
set -euo pipefail
cd "$(dirname "$0")/.."
dir=${1:-.github/workflows}
# Workflow keywords that are followed by an expression but are not env keys.
keys='if|name|uses|with|run|env|needs|description|default|type|options|working-directory|shell|timeout-minutes|permissions'
bad=0
for f in "$dir"/*.yml; do
  if [ ! -f "$f" ]; then continue; fi
  hits=$(grep -nE '^[[:space:]]+[A-Za-z_][A-Za-z0-9_-]*:[[:space:]]*\$\{\{[[:space:]]*inputs\.(artifact_upload_url|signing_url)' "$f" \
         | grep -vE "^[0-9]+:[[:space:]]+(${keys}):" || true)
  if [ -z "$hits" ]; then continue; fi
  while IFS= read -r hit; do
    n=${hit%%:*}
    echo "::error file=$f,line=$n::a credential input is a step env value; read it from GITHUB_EVENT_PATH instead"
    bad=1
  done <<< "$hits"
done
if [ "$bad" = 0 ]; then
  echo "workflow credential inputs: no step env carries one"
fi
exit "$bad"
