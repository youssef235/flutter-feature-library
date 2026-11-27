#!/usr/bin/env python3
"""Removes `const` from expressions the analyzer reports as non-constant.
Usage: unconst.py <package_dir>   (runs flutter analyze itself, up to 8 passes)"""
import os, re, subprocess, sys
pkg = sys.argv[1]
env = dict(os.environ); env['PATH'] = os.path.expanduser('~/flutter/bin') + ':' + env['PATH']
pat = re.compile(r'error .* • (\S+):(\d+):(\d+) • (const_with_non_constant_argument|const_with_non_const|invalid_constant|non_constant_list_element|const_eval_\w+|non_constant_map_element|non_constant_default_value)$')
for _ in range(8):
    out = subprocess.run(['flutter', 'analyze'], cwd=pkg, env=env, capture_output=True, text=True).stdout
    errs = {}
    for line in out.splitlines():
        m = pat.search(line.strip().replace('  ', ' ')) or pat.search(line)
        if m and m.group(4) != 'non_constant_default_value':
            errs.setdefault(m.group(1), []).append((int(m.group(2)), int(m.group(3))))
    if not errs: break
    for f, locs in errs.items():
        path = os.path.join(pkg, f)
        lines = open(path, encoding='utf-8').read().split('\n')
        for (ln, col) in sorted(locs, reverse=True):
            # walk backwards from the error to the nearest `const ` keyword
            i, c = ln - 1, col - 1
            found = False
            while i >= 0 and ln - 1 - i < 40:
                seg = lines[i][:c] if i == ln - 1 else lines[i]
                k = seg.rfind('const ')
                if k >= 0:
                    lines[i] = lines[i][:k] + lines[i][k+6:]
                    found = True
                    break
                i -= 1
        open(path, 'w', encoding='utf-8').write('\n'.join(lines))
print(pkg, 'done')
