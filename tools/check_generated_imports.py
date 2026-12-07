#!/usr/bin/env python3
"""D9: the generated app must not reach builder code.

Roots: app/lib/main_generated.dart, app/lib/generated/registry.g.dart and
every file in app/lib/shell/. The check follows relative imports (and
`package:banna_app/...` imports) transitively and fails when a root reaches a
banned builder file. Usage: check_generated_imports.py [lib_dir]
"""
import os
import re
import sys

BANNED = {
    "apps_store.dart", "apps_api.dart", "components_screen.dart",
    "home_screen.dart", "version_guard.dart", "app_pages.dart",
    "build_config.dart", "component_info.dart", "component_requires.dart",
    "main.dart",
}
IMPORT = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""", re.M)


def resolve(lib, src, target):
    if target.startswith("package:banna_app/"):
        return os.path.normpath(os.path.join(lib, target[len("package:banna_app/"):]))
    if target.startswith("package:") or target.startswith("dart:"):
        return None
    return os.path.normpath(os.path.join(os.path.dirname(src), target))


def closure(lib, root):
    seen, stack, hits = set(), [root], []
    while stack:
        f = stack.pop()
        if f in seen or not os.path.isfile(f):
            continue
        seen.add(f)
        text = open(f, encoding="utf-8").read()
        for t in IMPORT.findall(text):
            r = resolve(lib, f, t)
            if r is None:
                continue
            base = os.path.basename(r)
            rel = os.path.relpath(r, lib)
            # preview_shell.dart is allowed only inside lib/shell/.
            if base in BANNED or (base == "preview_shell.dart" and not rel.startswith("shell" + os.sep)):
                hits.append((os.path.relpath(f, lib), t))
            stack.append(r)
    return hits


def main():
    # Canonical, because closure() compares normpath'd targets with what this root
    # builds: a mixed-separator root makes every comparison miss and the check pass.
    lib = os.path.normpath(sys.argv[1] if len(sys.argv) > 1 else "app/lib")
    roots = [os.path.join(lib, "main_generated.dart"),
             os.path.join(lib, "generated", "registry.g.dart")]
    shell = os.path.join(lib, "shell")
    if os.path.isdir(shell):
        roots += [os.path.join(shell, n) for n in sorted(os.listdir(shell)) if n.endswith(".dart")]
    bad = []
    for r in roots:
        for h in closure(lib, r):
            bad.append((os.path.relpath(r, lib),) + h)
    if bad:
        print("GENERATED-APP IMPORT VIOLATION (D9):")
        for root, f, t in sorted(set(bad)):
            print(f"  {root} reaches {t} (imported in {f})")
        return 1
    print("generated-app imports OK: no builder code reachable")
    return 0


sys.exit(main())
