#!/usr/bin/env python3
"""Start the first-screen fonts downloading before the engine asks for them.

Why: with `--web-content-hash` the font files carry a hash in their name, so
index.html cannot name them by hand. The engine also asks for them late: on a
throttled 1Mbps profile the first-frame fonts only start downloading at 26.8s,
after canvaskit.wasm finishes, and add ~3s on top of a 29.7s first frame.

A `<link rel="preload" as="fetch" crossorigin>` makes the browser start them at
t≈0.5s instead, in parallel with the engine. They land in the HTTP cache, which
`immutable` keeps for a year, so the engine's own fetch is served from disk.

usage: tools/inject_preloads.py <build dir>
"""
import json
import os
import re
import sys

# The families app/lib/fonts.dart loads before runApp: the display family
# (Alexandria) and the text family (IBMPlexSansArabic), every weight of each.
FIRST_SCREEN = ("Alexandria-", "IBMPlexSansArabic-")


def main(argv):
    if len(argv) != 2:
        print("usage: inject_preloads.py <build dir>", file=sys.stderr)
        return 2
    build = argv[1]
    index = os.path.join(build, "index.html")
    manifest = os.path.join(build, "precache_manifest.json")
    for path in (index, manifest):
        if not os.path.isfile(path):
            print(f"inject_preloads: no {path}", file=sys.stderr)
            return 1

    entries = json.load(open(manifest)).get("entries", [])
    fonts = [
        e["url"]
        for e in entries
        if e["url"].endswith(".woff2")
        and any(name in os.path.basename(e["url"]) for name in FIRST_SCREEN)
    ]
    if not fonts:
        print("inject_preloads: no first-screen fonts in the manifest", file=sys.stderr)
        return 1

    html = open(index, encoding="utf-8").read()
    links = "".join(
        f'  <link rel="preload" href="{url}" as="fetch" crossorigin>\n' for url in fonts
    )
    block = "  <!-- The first-screen fonts, started before the engine asks for them. -->\n" + links
    if "</head>" not in html:
        print("inject_preloads: no </head> in index.html", file=sys.stderr)
        return 1
    # Idempotent: a rebuild replaces the block rather than adding a second one.
    html = re.sub(r"  <!-- The first-screen fonts.*?</link>\n", "", html, flags=re.S)
    html = html.replace("</head>", block + "</head>", 1)
    open(index, "w", encoding="utf-8").write(html)
    total = sum(
        e["size"] for e in entries if e["url"] in fonts
    )
    print(f"preloads: {len(fonts)} first-screen font files, {total} bytes")
    for url in fonts:
        print(f"  {url}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
