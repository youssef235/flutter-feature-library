#!/usr/bin/env python3
"""Cut the bundled Arabic families down to the characters an app can draw.

Why: a full Noto Sans Arabic is 845KB and Cairo 600KB; the web build loads them
before the first frame. The glyphs an app actually uses are Arabic, Latin,
digits, punctuation and a little currency.

What is kept, and why each range is here:
  U+0020-007E   Basic Latin: product names, prices, ids, Latin brand text.
  U+00A0-00FF   Latin-1: accents in imported product names, NBSP, ×, °.
  U+0600-06FF   Arabic: letters, tashkeel, Arabic-Indic digits, ٪ ، ؛ ؟.
  U+0750-077F   Arabic Supplement (African/Arabic extended letters).
  U+08A0-08FF   Arabic Extended-A.
  (Presentation Forms A/B are NOT kept: the shaper builds them from the base
  letters and the features below. Keeping them doubled the file for glyphs a
  correct shaper never asks for. If a screen ever shows a broken ligature, the
  goldens catch it before a deploy.)
  U+200C-200D   ZWNJ / ZWJ: Arabic text shaping needs them.
  U+200E-200F   LRM / RLM: the app mixes Arabic and Latin.
  U+2010-2027   Hyphen, dashes, quotes, ellipsis, bullet, dagger.
  U+2030-205E   Per-mille, primes, fractions, brackets.
  U+20AA-20CF   Currency symbols (₪ ﷼ etc. that appear in price strings).
  U+2212, U+2215  Minus, division slash.
  U+25A0-25FF   Geometric shapes: bullet squares, check marks in some fonts.
  U+0660-0669 (inside 0600-06FF) Arabic-Indic digits ٠١٢٣٤٥٦٧٨٩.
  U+00A0, U+202F  Narrow no-break space used by Arabic number formatting.

usage: tools/subset_fonts.py [--check]
  --check  only report what the subset would save, write nothing.
"""
from __future__ import annotations

import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "app", "assets", "fonts")

FONTS = [
    "NotoSansArabic.ttf",
    "Cairo.ttf",
    "Alexandria-SemiBold.ttf",
    "Alexandria-Bold.ttf",
    "IBMPlexSansArabic-Regular.ttf",
    "IBMPlexSansArabic-Medium.ttf",
    "IBMPlexSansArabic-SemiBold.ttf",
]

UNICODES = (
    "U+0020-007E,U+00A0-00FF,U+0600-06FF,U+0750-077F,U+08A0-08FF,"
    "U+200C-200F,U+2010-2027,U+2030-205E,"
    "U+20AA-20CF,U+2212,U+2215,U+25A0-25FF,U+202F"
)

# Only the features Arabic text needs: contextual joining, required/common
# ligatures, marks, and fractions for prices. Everything else (stylistic sets,
# historical forms, and the ~20 features a full font carries) is dropped.
FEATURES = "ccmp,locl,mark,mkmk,rlig,liga,calt,init,medi,fina,isol,frac,numr,dnom"


def main(argv: list[str]) -> int:
    check = "--check" in argv
    total_before = total_after = 0
    for name in FONTS:
        path = os.path.join(FONT_DIR, name)
        if not os.path.exists(path):
            print(f"missing {name}")
            return 1
        before = os.path.getsize(path)
        total_before += before
        if check:
            out = path + ".subset"
        else:
            out = path + ".subset"
        cmd = [
            sys.executable,
            "-m",
            "fontTools.subset",
            path,
            f"--unicodes={UNICODES}",
            f"--layout-features={FEATURES}",
            "--name-IDs=*",
            "--hinting",
            f"--output-file={out}",
        ]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            print(f"subset failed for {name}:\n{res.stderr[-800:]}")
            return 1
        after = os.path.getsize(out)
        total_after += after
        print(f"{name}: {before:>8} -> {after:>8} bytes ({(1 - after / before) * 100:.0f}% smaller)")
        # Web gets woff2 (roughly half of the subset TTF); every other platform
        # keeps the TTF, which is what Android can load.
        woff2 = os.path.join(FONT_DIR, name.rsplit(".", 1)[0] + ".woff2")
        res2 = subprocess.run(
            [sys.executable, "-m", "fontTools.ttLib.woff2", "compress", out, "--output-file", woff2],
            capture_output=True, text=True,
        )
        if res2.returncode != 0:
            print(f"woff2 failed for {name}:\n{res2.stderr[-500:]}")
            return 1
        print(f"  woff2: {os.path.getsize(woff2):>8} bytes")
        if check:
            os.remove(out)
            os.remove(woff2)
        else:
            os.replace(out, path)
    print(f"total: {total_before} -> {total_after} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
