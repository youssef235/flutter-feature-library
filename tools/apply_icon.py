#!/usr/bin/env python3
"""Put the app's launcher icon and its display name into the build.

The platform serves one zip per app (GET /api/v1/app-icon/<appId>/bundle.zip)
holding every Android density, the adaptive icon and the full iOS AppIcon
set, already resized. ICON_URL carries it into the build. This script
unzips those files into the project and writes the app name into the iOS
Info.plist, which the generator never touched: without that step an iPhone
installs the app as "Demo App" with the Flutter logo on it.

The export's root IS the app (android/ and ios/ sit directly under it); the
GitHub workflow checks out the app under app/. Both layouts are resolved
here instead of guessed.
"""
import io
import os
import sys
import urllib.request
import zipfile

NAME = os.environ.get("BANNA_APP_NAME", "").strip()
URL = os.environ.get("ICON_URL", "").strip()

# A project root holds both platforms directly inside it.
ROOT_CANDIDATES = (".", "app")
ALLOWED_PREFIXES = ("android/", "ios/")
PLIST = os.path.join("ios", "Runner", "Info.plist")


def resolve_root():
    for candidate in ROOT_CANDIDATES:
        if os.path.isdir(os.path.join(candidate, "android")) and os.path.isdir(
                os.path.join(candidate, "ios")):
            return candidate
    print("project root not found. Looked for android/ and ios/ under:")
    for candidate in ROOT_CANDIDATES:
        print("  " + os.path.abspath(candidate))
    return None


def download(url):
    req = urllib.request.Request(url, headers={"User-Agent": "binaa-ci/1.0"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def safe_entries(archive):
    """Only the two platform trees, and never a path that climbs out."""
    for info in archive.infolist():
        name = info.filename
        if info.is_dir():
            continue
        if not name.startswith(ALLOWED_PREFIXES):
            print("skipping entry outside the platform trees: " + name)
            continue
        if ".." in name.split("/") or name.startswith("/"):
            print("skipping entry with an unsafe path: " + name)
            continue
        yield info


def apply_icon(root):
    if not URL:
        print("ICON_URL is empty; the build keeps the icons it already has.")
        return 0
    try:
        payload = download(URL)
    except Exception as exc:
        print("could not download the icon bundle: " + str(exc))
        return 1
    try:
        archive = zipfile.ZipFile(io.BytesIO(payload))
    except zipfile.BadZipFile:
        print("the icon bundle is not a zip")
        return 1
    written = 0
    with archive:
        for info in safe_entries(archive):
            target = os.path.join(root, info.filename)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with archive.open(info) as src, open(target, "wb") as out:
                out.write(src.read())
            written += 1
    print("icon files written: %d" % written)
    return 0 if written else 1


def apply_name(root):
    if not NAME:
        print("BANNA_APP_NAME is empty; the display name is left alone.")
        return 0
    path = os.path.join(root, PLIST)
    if not os.path.isfile(path):
        print("Info.plist not found at " + os.path.abspath(path))
        return 1
    text = open(path, encoding="utf-8").read()
    escaped = (NAME.replace("&", "&amp;").replace("<", "&lt;")
               .replace(">", "&gt;"))
    changed = 0
    for key in ("CFBundleDisplayName", "CFBundleName"):
        anchor = "<key>%s</key>" % key
        start = text.find(anchor)
        if start < 0:
            print("Info.plist has no " + key)
            continue
        value_start = text.find("<string>", start)
        value_end = text.find("</string>", value_start)
        if value_start < 0 or value_end < 0:
            print("Info.plist has a broken " + key)
            continue
        text = (text[:value_start] + "<string>" + escaped
                + text[value_end:])
        changed += 1
    open(path, "w", encoding="utf-8").write(text)
    print("display name written: %d key(s)" % changed)
    return 0 if changed else 1


def main():
    root = resolve_root()
    if root is None:
        return 1
    rc = apply_icon(root)
    rc_name = apply_name(root)
    return rc or rc_name


if __name__ == "__main__":
    sys.exit(main())
