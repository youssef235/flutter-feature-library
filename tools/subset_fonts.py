#!/usr/bin/env python3
"""Cut the bundled Arabic families down to the characters an app can draw.

Why: a full Noto Sans Arabic is 845KB and Cairo 600KB; the web build loads them
before the first frame. The glyphs an app actually uses are Arabic, Latin,
digits, punctuation and a little currency.

What is kept, and why each range is here:
  U+0020-007E   Basic Latin: product names, prices, ids, Latin brand text.
  U+00A0-00FF   Latin-1: accents in imported product names, NBSP, ×, °.
  U+0100-017F   Latin Extended-A: ş ğ ž č ł — Turkish/Balkan names.
  U+0180-024F   Latin Extended-B.
  U+0300-036F   Combining diacritics.
  U+1E00-1EFF   Latin Extended Additional: Vietnamese and other stacked marks.
  U+0600-06FF   Arabic: letters, tashkeel, Arabic-Indic digits, ٪ ، ؛ ؟.
  U+0750-077F   Arabic Supplement (African/Arabic extended letters).
  U+08A0-08FF   Arabic Extended-A.
  U+FB50-FDFF   Arabic Presentation Forms-A: ligatures and the ornate brackets
                a merchant can type into a product name.
  U+FE70-FEFF   Arabic Presentation Forms-B: contextual forms. A correct shaper
                builds them from the base letters, but the content is a
                merchant's, not ours, so they stay in the file.
  U+2000-200F   Spaces, ZWNJ / ZWJ (shaping needs them), LRM / RLM.
  U+2010-2027   Hyphen, dashes, quotes, ellipsis, bullet, dagger.
  U+2030-205E   Per-mille, primes, fractions, brackets.
  U+20A0-20CF   Currency symbols (€ ₪ ﷼ etc. that appear in price strings).
  U+2100-214F   Letterlike symbols: № ™ ℃, common in product names.
  U+2200-22FF   Maths: − ÷ ≈ ≤ ≥ ±.
  U+25A0-25FF   Geometric shapes: bullet squares, check marks in some fonts.
  U+2600-26FF   Misc symbols: ★ ☎ ⚠ a merchant may type.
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
    "U+0020-007E,U+00A0-00FF,U+0100-017F,U+0180-024F,U+0300-036F,U+1E00-1EFF,"
    "U+0600-06FF,U+0750-077F,U+08A0-08FF,U+FB50-FDFF,U+FE70-FEFF,"
    "U+2000-200F,U+2010-202F,U+2030-205E,"
    "U+20A0-20CF,U+2100-214F,U+2200-22FF,U+2600-26FF,U+25A0-25FF"
)

# The content is a merchant's, so the coverage is by Unicode block, never by the
# characters our own screens happen to use: a product name with ژ or گ must not
# come out as an empty box.
#
# Only the features text rendering needs: contextual joining, ligatures, mark
# positioning (mark/mkmk above/below for tashkeel), kerning (kern/curs/dist),
# RTL mirroring (rtlm), variable-font feature variation (rvrn), and fractions
# for prices. Everything else (stylistic sets, small caps, oldstyle figures,
# sub/superscript, and the rest of the ~20 features a full font carries) is
# dropped.
#
# kern is not optional. Without it every kerned pair loses its adjustment and
# whole text runs shift a pixel or two sideways: that is a layout change, not a
# glyph change, and it is what the golden diff caught the first time round.
FEATURES = (
    "ccmp,locl,mark,mkmk,abvm,blwm,kern,curs,dist,rtlm,rvrn,"
    "rlig,liga,calt,init,medi,fina,isol,frac,numr,dnom"
)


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
