#!/usr/bin/env python3
"""Replaces hardcoded brand colors in feature code with MidnightTint tokens.
sky/violet/amber accents -> MidnightTint.<tint>.acc (with alpha variants),
tint ink colors -> MidnightTint.<tint>.ink. Status colors (red/green) and
rating gold are left alone on purpose."""
import re, sys, glob
BRAND = {'38BDF8': ('sky', 'acc'), 'A78BFA': ('violet', 'acc'), 'FBBF24': ('amber', 'acc')}
INK = {'082F49': ('sky', 'ink'), '1E1040': ('violet', 'ink')}
SKIP_FILES = ('rating_screen.dart', 'store_reviews_screen.dart', 'orders_format.dart')
changed = 0
for f in glob.glob('features/*/lib/**/*.dart', recursive=True):
    if f.endswith(SKIP_FILES): continue
    s = open(f, encoding='utf-8').read(); o = s
    def sub(m):
        a, rgb = m.group(1), m.group(2).upper()
        tbl = BRAND.get(rgb) or INK.get(rgb)
        if not tbl: return m.group(0)
        base = 'MidnightTint.%s.%s' % tbl
        if a.upper() == 'FF': return base
        return '%s.withValues(alpha: %.3f)' % (base, int(a, 16) / 255)
    s = re.sub(r'Color\(0x([0-9A-Fa-f]{2})([0-9A-Fa-f]{6})\)', sub, s)
    # top-level `const Color _x = MidnightTint...;` is no longer const
    s = re.sub(r'^const Color (\w+) = (MidnightTint\.[^;]+);', r'Color get \1 => \2;', s, flags=re.M)
    if s != o:
        open(f, 'w', encoding='utf-8').write(s); changed += 1
print('files changed', changed)
