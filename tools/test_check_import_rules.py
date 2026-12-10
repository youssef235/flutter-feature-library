#!/usr/bin/env python3
"""The import rule must fail on a real violation, not only pass on a clean tree."""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_import_rules as rules


def tree(files):
    root = tempfile.mkdtemp()
    for path, text in files.items():
        full = os.path.join(root, path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w", encoding="utf-8") as f:
            f.write(text)
    return root


class ImportRulesTest(unittest.TestCase):
    def test_clean_tree_passes(self):
        root = tree(
            {
                "features/demo/lib/demo.dart": "import 'package:app_core/app_core.dart';\n",
                "app/lib/main.dart": "import 'package:app_core/app_core.dart';\n",
                "app/lib/main_web.dart": "import 'package:site_shell/site_shell.dart';\n",
            }
        )
        self.assertEqual(rules.check(root), [])

    def test_feature_importing_the_site_fails(self):
        root = tree({"features/demo/lib/demo.dart": "import 'package:site_shell/site_shell.dart';\n"})
        problems = rules.check(root)
        self.assertEqual(len(problems), 1)
        self.assertIn("imports the site", problems[0][2])

    def test_feature_importing_the_tokens_fails(self):
        root = tree({"features/demo/lib/demo.dart": "import 'package:site_tokens/site_tokens.dart';\n"})
        self.assertIn("imports the site", rules.check(root)[0][2])

    def test_feature_importing_the_app_fails(self):
        root = tree({"features/demo/lib/demo.dart": "import 'package:banna_app/shell/x.dart';\n"})
        self.assertIn("imports the app", rules.check(root)[0][2])

    def test_feature_importing_a_browser_library_fails(self):
        root = tree({"features/demo/lib/demo.dart": "import 'dart:html';\n"})
        self.assertIn("browser library", rules.check(root)[0][2])

    def test_app_entry_point_importing_the_shell_fails(self):
        root = tree(
            {"app/lib/main_generated.dart": "import 'package:site_shell/site_shell.dart';\n"}
        )
        self.assertIn("entry point imports the site", rules.check(root)[0][2])

    def test_feature_branching_on_kisweb_fails(self):
        root = tree(
            {"features/demo/lib/demo.dart": "final wide = kIsWeb;\n"}
        )
        self.assertIn("kIsWeb", rules.check(root)[0][2])

    def test_the_pinned_kisweb_line_passes(self):
        path, line = sorted(rules.KISWEB_PINNED)[0]
        body = ["// filler"] * (line - 1) + ["final mapOn = !kIsWeb;"]
        root = tree({path: "\n".join(body) + "\n"})
        self.assertEqual(rules.check(root), [])


if __name__ == "__main__":
    unittest.main()
