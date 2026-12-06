#!/usr/bin/env python3
"""Put the app's launcher icon and its display name into the build.

The platform serves one zip per app (GET /api/v1/app-icon/<appId>/bundle.zip)
holding every Android density, the adaptive icon and the full iOS AppIcon
set, already resized. ICON_URL carries it into the build. This script unzips
those files into the project and writes the app name into the iOS Info.plist,
which the generator never touched: without that step an iPhone installs the
app as "Demo App" with the Flutter logo on it.

The step is best effort on purpose. It reports what it did and what it could
not do, and its exit code never stops the build: a missing icon or an
unreachable bundle must not cost the customer their APK. Callers run it with
check=False and keep the printed lines as the record.

The export's root IS the app (android/ and ios/ sit directly under it); the
GitHub workflow checks out the app under app/. Both layouts are resolved
here instead of guessed. An export may hold only one of the two platform
trees, which is normal for a single-platform build.
"""
import io
import os
import sys
import time
import urllib.request
import zipfile

NAME = os.environ.get("BANNA_APP_NAME", "").strip()
URL = os.environ.get("ICON_URL", "").strip()

# A project root holds the platform trees directly inside it.
ROOT_CANDIDATES = (".", "app")
ALLOWED_PREFIXES = ("android/", "ios/")
PLIST = os.path.join("ios", "Runner", "Info.plist")
PNG_MAGIC = b"\x89PNG\r\n\x1a\n"
COLOR_NAME = "ic_launcher_background"


def resolve_root():
    """The first candidate that holds at least one platform tree."""
    for candidate in ROOT_CANDIDATES:
        if os.path.isdir(os.path.join(candidate, "android")) or os.path.isdir(
                os.path.join(candidate, "ios")):
            return candidate
    print("project root not found. Looked for android/ or ios/ under:")
    for candidate in ROOT_CANDIDATES:
        print("  " + os.path.abspath(candidate))
    return None


def download(url):
    last = None
    for attempt in (1, 2):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "binaa-ci/1.0"})
            with urllib.request.urlopen(req, timeout=60) as resp:
                return resp.read()
        except Exception as exc:  # noqa: BLE001 - any transport error is the same answer
            last = exc
            if attempt == 1:
                time.sleep(3)
    raise last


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


def merge_color(existing, incoming):
    """Keep every color the project already declares and add the icon one."""
    if not existing.strip():
        return incoming
    if COLOR_NAME in existing:
        return existing
    cut = existing.rfind("</resources>")
    if cut < 0:
        return incoming
    body = incoming[incoming.find(">") + 1:]
    body = body[:body.rfind("</resources>")]
    return existing[:cut] + body + existing[cut:]


def write_entry(root, info, archive):
    target = os.path.join(root, info.filename)
    payload = archive.read(info)
    if info.filename.endswith(".png") and not payload.startswith(PNG_MAGIC):
        print("skipping entry that is not a PNG: " + info.filename)
        return False
    os.makedirs(os.path.dirname(target), exist_ok=True)
    if info.filename.endswith("values/colors.xml") and os.path.isfile(target):
        existing = open(target, encoding="utf-8").read()
        merged = merge_color(existing, payload.decode("utf-8"))
        open(target, "w", encoding="utf-8").write(merged)
        return True
    with open(target, "wb") as out:
        out.write(payload)
    return True


def apply_icon(root):
    if not URL:
        print("ICON_URL is empty; the build keeps the icons it already has.")
        return 0
    if not os.path.isdir(os.path.join(root, "android")) and not os.path.isdir(
            os.path.join(root, "ios")):
        print("no platform tree in the export; icons are left alone.")
        return 0
    try:
        payload = download(URL)
    except Exception as exc:  # noqa: BLE001
        print("BRANDING WARNING: could not download the icon bundle: " + str(exc))
        return 1
    try:
        archive = zipfile.ZipFile(io.BytesIO(payload))
    except zipfile.BadZipFile:
        print("BRANDING WARNING: the icon bundle is not a zip")
        return 1
    written = 0
    with archive:
        for info in safe_entries(archive):
            if write_entry(root, info, archive):
                written += 1
    print("icon files written: %d" % written)
    if not written:
        print("BRANDING WARNING: the icon bundle held nothing usable")
        return 1
    return 0


def apply_name(root):
    if not NAME:
        print("BANNA_APP_NAME is empty; the display name is left alone.")
        return 0
    path = os.path.join(root, PLIST)
    if not os.path.isfile(path):
        print("no iOS Info.plist in this export; the display name is left alone.")
        return 0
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
    if not changed:
        print("BRANDING WARNING: the display name could not be written")
        return 1
    return 0


def main():
    root = resolve_root()
    if root is None:
        print("BRANDING WARNING: no project root; icons and name are skipped")
        return 1
    rc = apply_icon(root)
    rc_name = apply_name(root)
    if rc or rc_name:
        print("BRANDING WARNING: the icon/name step finished with problems; "
              "the build continues with what the generator produced")
    return rc or rc_name


if __name__ == "__main__":
    sys.exit(main())
