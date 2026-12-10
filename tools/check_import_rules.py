#!/usr/bin/env python3
"""Import rules for the web work: the layers may not reach into each other.

The site is a second entry point on the same features, not a fork of them.
That only holds if the features cannot see the site or the app:

  1. A feature package (`features/*/lib`) may not import the app
     (`package:banna_app/...`) or the site packages (`site_shell`,
     `site_tokens`, any `package:site_*`).
  2. A feature package may not import a browser-only library
     (`dart:html`, `dart:js*`, `dart:ui_web`, `package:web/`): the same code
     compiles for Android and iOS.
  3. The app entry points (`app/lib/main.dart`, `app/lib/main_generated.dart`)
     may not import the site shell or the site tokens. `main_web.dart` is the
     one entry point that may: it is where the site is assembled.
  4. A feature may not branch on `kIsWeb`. The web look comes from the host
     passing a parameter, never from the feature asking where it runs.
     One call site predates this rule and is pinned below; it goes away in
     the build-enablement stage, and the pin with it.

  tools/check_import_rules.py            # check the tree
  tools/check_import_rules.py --root DIR # check another tree (tests)
"""
import argparse
import os
import re
import sys

IMPORT = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""", re.M)
KISWEB = re.compile(r"\bkIsWeb\b")

SITE_PACKAGES = ("site_shell", "site_tokens")
BROWSER_LIBS = ("dart:html", "dart:js", "dart:js_interop", "dart:js_util", "dart:ui_web")
BROWSER_PREFIXES = ("package:web/",)

# The app entry points that must stay free of the site.
APP_ENTRY_POINTS = ("app/lib/main.dart", "app/lib/main_generated.dart")

# Pinned exceptions: (path, line). They are removed with the code they cover.
# booking_branches asks `kIsWeb` to hide the map on the web; the host will pass
# `mapEnabled` instead in the build-enablement stage.
KISWEB_PINNED = {
    (
        "features/booking_branches/lib/src/presentation/screens/booking_branches_screen.dart",
        48,
    ),
}


def dart_files(root):
    for base in ("features", "app/lib"):
        start = os.path.join(root, base)
        for dirpath, _dirnames, filenames in os.walk(start):
            for name in filenames:
                if name.endswith(".dart"):
                    yield os.path.relpath(os.path.join(dirpath, name), root)


def is_feature(path):
    return path.startswith("features" + os.sep) and (os.sep + "lib" + os.sep) in path


def check(root):
    """Returns a list of (path, line, message)."""
    problems = []
    for path in sorted(dart_files(root)):
        full = os.path.join(root, path)
        with open(full, encoding="utf-8") as f:
            text = f.read()
        lines = text.splitlines()
        for match in IMPORT.finditer(text):
            target = match.group(1)
            line = text[: match.start()].count("\n") + 1
            if is_feature(path):
                if target.startswith("package:banna_app/"):
                    problems.append((path, line, "a feature imports the app: %s" % target))
                elif any(target.startswith("package:%s/" % p) for p in SITE_PACKAGES) or (
                    target.startswith("package:site_")
                ):
                    problems.append((path, line, "a feature imports the site: %s" % target))
                if target in BROWSER_LIBS or target.startswith(BROWSER_PREFIXES):
                    problems.append((path, line, "a feature imports a browser library: %s" % target))
            if path in APP_ENTRY_POINTS:
                if any(target.startswith("package:%s/" % p) for p in SITE_PACKAGES) or (
                    target.startswith("package:site_")
                ):
                    problems.append(
                        (path, line, "the app entry point imports the site: %s" % target)
                    )
        if is_feature(path):
            for index, line_text in enumerate(lines, start=1):
                if line_text.lstrip().startswith(("import ", "export ")):
                    continue
                if KISWEB.search(line_text) and (path, index) not in KISWEB_PINNED:
                    problems.append(
                        (path, index, "a feature branches on kIsWeb: the host passes a parameter")
                    )
    return problems


def main(argv):
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    args = parser.parse_args(argv)
    root = os.path.abspath(args.root)
    problems = check(root)
    if problems:
        for path, line, message in problems:
            print("FAIL %s:%d: %s" % (path, line, message))
        print("FAIL import rules: %d violation(s)" % len(problems))
        return 1
    files = sum(1 for _ in dart_files(root))
    print("PASS import rules: %d files, no feature reaches the app, the site or a browser library"
          % files)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
