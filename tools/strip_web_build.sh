#!/usr/bin/env bash
# Drop what a deployed web build never serves.
#
# `flutter build web` writes debug symbol maps and engine symbol files next to
# the app: *.symbols (up to ~8MB), *.js.map / *.map. They are useful when
# debugging a stack trace, never fetched by a browser, and they still upload on
# every deploy and inflate the deploy size (which Cloudflare counts, and which
# makes "how big is the site" unreadable).
#
# A JS build also carries the Wasm engine (skwasm*, wimp*), which only a
# `--wasm` build can ever request. Those are dropped from a JS build only, and
# the script refuses to guess: it looks for main.dart.js / main.dart.wasm and
# stops loudly when it cannot tell which build it was given.
#
# canvaskit/canvaskit.wasm, canvaskit/chromium/ and canvaskit/webparagraph/ are
# KEPT: flutter_bootstrap.js picks between them at runtime (chromium for
# Chromium, webparagraph when the browser reports text clusters), so removing
# one changes what some browsers load.
#
# The bundled fonts ship twice: `.ttf` for the platforms whose text engine wants
# it and `.woff2` for the web (app/lib/fonts.dart picks by `kIsWeb`). A web build
# only ever fetches the `.woff2`, so the `.ttf` beside it is ~1.7MB that no
# browser asks for. Each one is deleted only when its `.woff2` sibling is
# present in the build, so a family can never end up with no file at all.
#
# NOTICES is NOT removed: it is the license attribution the engine ships, and
# deleting it is a legal problem, not an optimization.
#
# usage: tools/strip_web_build.sh <build dir>
set -euo pipefail
DIR="${1:?build dir}"
[ -d "$DIR" ] || { echo "strip_web_build: no such dir: $DIR" >&2; exit 1; }

if [ -f "$DIR/main.dart.wasm" ]; then
  BUILD_KIND=wasm
elif compgen -G "$DIR/main.dart*.js" > /dev/null; then
  # main.dart.js, or main.dart.<hash>.js from --web-content-hash.
  BUILD_KIND=js
else
  echo "strip_web_build: cannot tell whether $DIR is a JS build or a Wasm build (no main.dart.js and no main.dart.wasm). Refusing to delete engine files." >&2
  exit 1
fi
echo "build kind: $BUILD_KIND"

before="$(du -sb "$DIR" | cut -f1)"
find "$DIR" -type f \( -name '*.symbols' -o -name '*.map' \) -print -delete | sed 's|^|removed: |'
if [ "$BUILD_KIND" = js ]; then
  find "$DIR/canvaskit" -type f \( -name 'skwasm*' -o -name 'wimp*' \) -print -delete | sed 's|^|removed (wasm-only engine): |'
fi
while IFS= read -r ttf; do
  woff2="${ttf%.ttf}.woff2"
  if [ -f "$woff2" ]; then
    rm -f "$ttf" && echo "removed (web uses the woff2): $ttf"
  else
    echo "kept (no woff2 beside it): $ttf"
  fi
done < <(find "$DIR" -type f -name '*.ttf' | sort)
# The precache manifest lists what the service worker keeps offline. Files this
# script just deleted must not stay in it: a manifest entry for a file that is
# not on disk is a broken precache, and the version check treats a missing
# listed file as a corrupt build.
if [ -f "$DIR/precache_manifest.json" ]; then
  python3 - "$DIR" <<'PY'
import json, os, sys
d = sys.argv[1]
p = os.path.join(d, "precache_manifest.json")
man = json.load(open(p))
entries = man.get("entries", [])
kept = [e for e in entries if os.path.isfile(os.path.join(d, e["url"]))]
man["entries"] = kept
json.dump(man, open(p, "w"))
print(f"precache manifest: {len(entries)} -> {len(kept)} entries")
PY
fi

after="$(du -sb "$DIR" | cut -f1)"
echo "deploy size: $before -> $after bytes (saved $((before - after)))"
