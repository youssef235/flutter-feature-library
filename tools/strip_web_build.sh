#!/usr/bin/env bash
# Drop what a deployed web build never serves.
#
# `flutter build web` writes debug symbol maps and engine symbol files next to
# the app: *.symbols (up to ~8MB), *.js.map / *.map. They are useful when
# debugging a stack trace, never fetched by a browser, and they still upload on
# every deploy and inflate the deploy size (which Cloudflare counts, and which
# makes "how big is the site" unreadable).
#
# NOTICES is NOT removed: it is the license attribution the engine ships, and
# deleting it is a legal problem, not an optimization.
#
# usage: tools/strip_web_build.sh <build dir>
set -euo pipefail
DIR="${1:?build dir}"
[ -d "$DIR" ] || { echo "strip_web_build: no such dir: $DIR" >&2; exit 1; }

before="$(du -sb "$DIR" | cut -f1)"
find "$DIR" -type f \( -name '*.symbols' -o -name '*.map' \) -print -delete | sed 's|^|removed: |'
after="$(du -sb "$DIR" | cut -f1)"
echo "deploy size: $before -> $after bytes (saved $((before - after)))"
