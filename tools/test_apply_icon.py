#!/usr/bin/env python3
"""Offline test for tools/apply_icon.py: a fixture tree, a fixture zip and a
file:// URL stand in for the platform, so nothing here touches the network."""
import os
import subprocess
import sys
import tempfile
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "apply_icon.py")

PLIST = """<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
\t<key>CFBundleDisplayName</key>
\t<string>Demo App</string>
\t<key>CFBundleExecutable</key>
\t<string>Runner</string>
\t<key>CFBundleName</key>
\t<string>demo_app</string>
</dict>
</plist>
"""

PNG = b"\x89PNG\r\n\x1a\n" + b"payload"
COLORS = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#F59E0B</color>
</resources>
"""


def build_tree(base, with_app_dir=False, android=True, ios=True):
    root = os.path.join(base, "app") if with_app_dir else base
    if android:
        os.makedirs(os.path.join(root, "android", "app", "src", "main", "res"), exist_ok=True)
        os.makedirs(os.path.join(root, "android", "app", "src", "main", "res", "values"),
                    exist_ok=True)
        open(os.path.join(root, "android", "app", "src", "main", "res", "values",
                          "colors.xml"), "w", encoding="utf-8").write("<resources/>")
    if ios:
        os.makedirs(os.path.join(root, "ios", "Runner"), exist_ok=True)
        open(os.path.join(root, "ios", "Runner", "Info.plist"), "w",
             encoding="utf-8").write(PLIST)
    return root


def build_zip(path):
    with zipfile.ZipFile(path, "w") as z:
        z.writestr("android/app/src/main/res/mipmap-mdpi/ic_launcher.png", PNG)
        z.writestr("android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml", b"<x/>")
        z.writestr("android/app/src/main/res/values/colors.xml", COLORS)
        z.writestr("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png", PNG)
        z.writestr("../../escape.txt", b"nope")
        z.writestr("notes.txt", b"nope")


def run(root, url, name):
    env = dict(os.environ, ICON_URL=url, BANNA_APP_NAME=name)
    return subprocess.run([sys.executable, SCRIPT], cwd=root, env=env,
                          capture_output=True, text=True)


def case(with_app_dir):
    base = tempfile.mkdtemp()
    root = build_tree(base, with_app_dir)
    bundle = os.path.join(base, "bundle.zip")
    build_zip(bundle)
    result = run(root, "file://" + bundle, "متجر الشرق")
    assert result.returncode == 0, result.stdout + result.stderr
    written = os.path.join(root, "android", "app", "src", "main", "res",
                           "mipmap-mdpi", "ic_launcher.png")
    assert open(written, "rb").read() == PNG
    adaptive = os.path.join(root, "android", "app", "src", "main", "res",
                            "mipmap-anydpi-v26", "ic_launcher.xml")
    assert os.path.isfile(adaptive)
    ios = os.path.join(root, "ios", "Runner", "Assets.xcassets",
                       "AppIcon.appiconset", "Icon-App-20x20@1x.png")
    assert os.path.isfile(ios)
    # Nothing outside the two platform trees, and no path climbing out.
    assert not os.path.exists(os.path.join(base, "escape.txt"))
    assert not os.path.exists(os.path.join(root, "notes.txt"))
    plist = open(os.path.join(root, "ios", "Runner", "Info.plist"),
                 encoding="utf-8").read()
    assert "<string>متجر الشرق</string>" in plist, plist
    assert "Demo App" not in plist
    assert "<key>CFBundleName</key>\n\t<string>متجر الشرق</string>" in plist, plist
    colors = open(os.path.join(root, "android", "app", "src", "main", "res",
                               "values", "colors.xml"), encoding="utf-8").read()
    assert "ic_launcher_background" in colors, colors


def case_keeps_existing_colors():
    base = tempfile.mkdtemp()
    root = build_tree(base)
    colors_path = os.path.join(root, "android", "app", "src", "main", "res", "values",
                               "colors.xml")
    open(colors_path, "w", encoding="utf-8").write(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <color name="brand">#123456</color>\n</resources>\n')
    bundle = os.path.join(base, "bundle.zip")
    build_zip(bundle)
    result = run(root, "file://" + bundle, "Zain")
    assert result.returncode == 0, result.stdout + result.stderr
    colors = open(colors_path, encoding="utf-8").read()
    assert "brand" in colors and "ic_launcher_background" in colors, colors


def case_android_only():
    """A single-platform export has no ios tree: icons land, name is skipped."""
    base = tempfile.mkdtemp()
    root = build_tree(base, android=True, ios=False)
    bundle = os.path.join(base, "bundle.zip")
    build_zip(bundle)
    result = run(root, "file://" + bundle, "Zain")
    assert result.returncode == 0, result.stdout + result.stderr
    assert os.path.isfile(os.path.join(root, "android", "app", "src", "main",
                                       "res", "mipmap-mdpi", "ic_launcher.png"))


def case_no_url():
    base = tempfile.mkdtemp()
    root = build_tree(base)
    result = run(root, "", "Zain")
    assert result.returncode == 0, result.stdout + result.stderr
    plist = open(os.path.join(root, "ios", "Runner", "Info.plist"),
                 encoding="utf-8").read()
    assert "<string>Zain</string>" in plist


def case_bad_zip():
    base = tempfile.mkdtemp()
    root = build_tree(base)
    broken = os.path.join(base, "broken.zip")
    open(broken, "wb").write(b"not a zip")
    result = run(root, "file://" + broken, "Zain")
    assert result.returncode == 1, result.stdout + result.stderr
    assert "not a zip" in result.stdout
    # The name still lands even when the icons could not.
    plist = open(os.path.join(root, "ios", "Runner", "Info.plist"),
                 encoding="utf-8").read()
    assert "<string>Zain</string>" in plist


def case_unreachable():
    base = tempfile.mkdtemp()
    root = build_tree(base)
    result = run(root, "file://" + os.path.join(base, "missing.zip"), "Zain")
    assert result.returncode == 1, result.stdout + result.stderr
    assert "BRANDING WARNING" in result.stdout


if __name__ == "__main__":
    case(with_app_dir=False)
    case(with_app_dir=True)
    case_keeps_existing_colors()
    case_android_only()
    case_no_url()
    case_bad_zip()
    case_unreachable()
    print("apply_icon: all cases OK")
