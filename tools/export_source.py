#!/usr/bin/env python3
"""P2-E step 9: reproducible source export of one generated app.

  tools/export_source.py --template <preset id | @blueprint.json> --app-id ID --app-name NAME \
      --out app.zip [--features a,b] [--theme-mode light|dark] [--primary #RRGGBB] [--secondary #RRGGBB]

Takes the COMMITTED tree (git archive HEAD), keeps app/, core/, the feature packages the
resolved set needs and the few tools/docs the build uses, runs tools/compose.dart and
tools/gen_app.sh on that copy, and writes build-metadata.json, blueprint.json and
README-EXPORT.md. The zip is deterministic: sorted paths, fixed timestamps and modes, no
build time anywhere. Same inputs and same commit give the same zip, byte for byte.
Only composed presets (docs/composition-supported.json) can be exported; others stop with an
error. No secrets: the API base URL is a build-time define and is not part of the export.
"""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, tarfile, tempfile, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FIXED = (2026, 1, 1, 0, 0, 0)
DART = shutil.which("dart") or "dart"
BASH = os.environ.get("BANNA_BASH") or shutil.which("bash") or "bash"

def sh(cmd, cwd, **kw):
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, **kw)
    if r.returncode != 0:
        sys.exit("%s failed:\n%s%s" % (" ".join(cmd), r.stdout, r.stderr))
    return r.stdout

def sha(b):
    return hashlib.sha256(b).hexdigest()

IMPORT = re.compile(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""", re.M)

def prune(tmp):
    """Keep only what the composed app uses: the feature packages its pubspec names and the
    app/lib files reachable from lib/main_generated.dart (the builder app is left out)."""
    pub = os.path.join(tmp, "app/pubspec.yaml")
    text = open(pub, encoding="utf-8").read()
    named = set(re.findall(r"path: \.\./features/([a-z0-9_]+)", text.split("# END FEATURES")[0]))
    for d in os.listdir(os.path.join(tmp, "features")):
        if d not in named:
            shutil.rmtree(os.path.join(tmp, "features", d))
    # dependencies outside the compose block on packages that are gone (builder-only)
    lines, out, skip = text.split("\n"), [], False
    for ln in lines:
        m = re.match(r"  feature_([a-z0-9_]+):\s*$", ln)
        if m and m.group(1) not in named and not ln.startswith("  # "):
            skip = True
            continue
        if skip and ln.startswith("    "):
            continue
        skip = False
        out.append(ln)
    out = "\n".join(out)
    # Platform-only card art: the builder wizard's SVG dependency and assets are not part of a generated app.
    out = re.sub(r"  # Platform only: card art[^\n]*\n  flutter_svg:[^\n]*\n", "", out)
    out = re.sub(r"  # Platform only: gallery picker[^\n]*\n  image_picker:[^\n]*\n", "", out)
    out = out.replace("    - assets/feature_art/\n", "")
    shutil.rmtree(os.path.join(tmp, "app/assets/feature_art"), ignore_errors=True)
    open(pub, "w", encoding="utf-8").write(out)
    lib = os.path.join(tmp, "app/lib")
    seen, stack = set(), [os.path.join(lib, "main_generated.dart")]
    while stack:
        f = stack.pop()
        if f in seen or not os.path.isfile(f):
            continue
        seen.add(f)
        for t in IMPORT.findall(open(f, encoding="utf-8").read()):
            if t.startswith("package:banna_app/"):
                stack.append(os.path.join(lib, t[len("package:banna_app/"):]))
            elif not t.startswith(("package:", "dart:")):
                stack.append(os.path.normpath(os.path.join(os.path.dirname(f), t)))
    for d, dirs, fs in os.walk(lib, topdown=False):
        for f in fs:
            if os.path.join(d, f) not in seen:
                os.remove(os.path.join(d, f))
        if not os.listdir(d):
            os.rmdir(d)

def flatten(tmp):
    """One project root: the app becomes the root of the export and the packages
    it uses are vendored inside it under packages/. Before this, core/ and
    features/ sat beside app/ as separate folders, so opening the export meant
    wiring the pieces together by hand before anything ran."""
    app = os.path.join(tmp, "app")
    pkgs = os.path.join(app, "packages")
    os.makedirs(pkgs, exist_ok=True)
    shutil.move(os.path.join(tmp, "core"), os.path.join(pkgs, "core"))
    shutil.move(os.path.join(tmp, "features"), os.path.join(pkgs, "features"))
    docs = os.path.join(tmp, "docs")
    if os.path.isdir(docs):
        shutil.move(docs, os.path.join(app, "docs"))
    pub = os.path.join(app, "pubspec.yaml")
    text = open(pub, encoding="utf-8").read()
    text = text.replace("path: ../core", "path: packages/core")
    text = text.replace("path: ../features/", "path: packages/features/")
    open(pub, "w", encoding="utf-8").write(text)
    # features/*/pubspec.yaml already points at ../../core, which is
    # packages/core from packages/features/<name> without a rewrite.
    return app


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--template", required=True)
    ap.add_argument("--app-id", required=True)
    ap.add_argument("--app-name", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--features", default="")
    ap.add_argument("--theme-mode", default="light")
    ap.add_argument("--primary", default="")
    ap.add_argument("--secondary", default="")
    ap.add_argument("--card", default="")
    ap.add_argument("--background", default="")
    ap.add_argument("--api-base", default="",
                    help="API root the exported app talks to (no /api/v1); "
                         "written into defines.json so flutter run works")
    a = ap.parse_args()
    info = os.path.join(ROOT, "tools/preset_info.py")
    preset = sh([sys.executable, info, "template", a.template], ROOT).strip()
    if subprocess.run([sys.executable, info, "composed", preset], cwd=ROOT).returncode != 0:
        sys.exit("preset %r is not composed (docs/composition-supported.json): no source export" % preset)
    selected = a.features or sh([sys.executable, info, "features", a.template], ROOT).strip()
    head = sh(["git", "rev-parse", "HEAD"], ROOT).strip()
    catalog = open(os.path.join(ROOT, "docs/contracts/real-catalog.sha"), encoding="utf-8").readline().strip()

    tmp = tempfile.mkdtemp()
    try:
        # features the resolved set needs (compose resolves requires and the always-on ids)
        ids = sh([DART, "run", "tools/compose.dart", "--features", selected, "--template", preset, "--print"], ROOT).strip().split(",")
        fac = json.load(open(os.path.join(ROOT, "docs/feature-factories.json"), encoding="utf-8"))["features"]
        paths = ["app", "core", "features"] + ["tools", "docs/presets", "docs/feature-dependencies.json",
                 "docs/feature-factories.json", "docs/composition-supported.json", "docs/legacy-package-id.json"]
        tar = subprocess.run(["git", "archive", "HEAD", "--"] + paths, cwd=ROOT, capture_output=True)
        if tar.returncode != 0:
            sys.exit("git archive failed: " + tar.stderr.decode())
        tarfile.open(fileobj=io.BytesIO(tar.stdout)).extractall(tmp, filter="data")
        for d in ("app/test", "app/integration_test", "app/build", "app/pubspec.lock",
                  "app/.wrangler"):
            p = os.path.join(tmp, d)
            shutil.rmtree(p) if os.path.isdir(p) else (os.path.exists(p) and os.remove(p))
        sh([DART, "run", "tools/compose.dart", "--features", selected, "--template", preset], tmp)
        prune(tmp)
        pkg = sh([BASH, "tools/gen_app.sh", a.app_id, a.app_name, preset], tmp).strip()
        pkg = pkg.split("package=")[-1].strip()

        blueprint = {"name": a.app_name, "settings": {"template": preset, "features": [x for x in selected.split(",") if x],
                     "themeMode": a.theme_mode, "primaryColor": a.primary, "secondaryColor": a.secondary,
                     "cardColor": a.card, "backgroundColor": a.background}}
        bp = json.dumps(blueprint, ensure_ascii=False, sort_keys=True, indent=2) + "\n"
        api = a.api_base.strip()
        defines = {"BANNA_AUTH_MODE": "app", "API_BASE_URL": api,
                   "BANNA_APP_ID": a.app_id, "BANNA_APP_NAME": a.app_name,
                   "BANNA_TEMPLATE": preset,
                   "BANNA_FEATURES": ",".join([x for x in selected.split(",") if x]),
                   "BANNA_THEME_MODE": a.theme_mode or "light",
                   "BANNA_PRIMARY": a.primary, "BANNA_SECONDARY": a.secondary,
                   "BANNA_CARD": a.card, "BANNA_BG": a.background}
        readme = README % {"name": a.app_name, "preset": preset, "features": ",".join(ids), "pkg": pkg,
                           "mode": a.theme_mode, "primary": a.primary, "secondary": a.secondary,
                           "card": a.card, "background": a.background,
                           "sha": head[:7], "selected": selected, "api": api or "(not set)"}
        root = flatten(tmp)
        files = {}
        for d, dirs, fs in os.walk(root):
            dirs.sort()
            for f in sorted(fs):
                p = os.path.join(d, f)
                files[os.path.relpath(p, root).replace(os.sep, "/")] = open(p, "rb").read()
        files["blueprint.json"] = bp.encode()
        files["defines.json"] = (json.dumps(defines, ensure_ascii=False,
                                            sort_keys=True, indent=2) + "\n").encode()
        files["README-EXPORT.md"] = readme.encode()
        inputs = {"library_sha": head, "catalog_sha": catalog, "preset": preset, "features": ids, "app_id": a.app_id,
                  "app_name": a.app_name,
                  "theme": {"mode": a.theme_mode, "primary": a.primary, "secondary": a.secondary,
                            "card": a.card, "background": a.background}}
        src = hashlib.sha256()
        for k in sorted(files):
            src.update(k.encode() + b"\0" + sha(files[k]).encode() + b"\n")
        meta = {"schema": 1, **inputs, "package_id": pkg,
                "input_sha256": sha(json.dumps(inputs, sort_keys=True, ensure_ascii=False).encode()),
                "source_sha256": src.hexdigest(), "file_count": len(files) + 1,
                "not_included": ["pubspec.lock (pub get resolves it)", "api base url (build-time define)", "tests"]}
        files["build-metadata.json"] = (json.dumps(meta, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode()
        with zipfile.ZipFile(a.out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for k in sorted(files):
                zi = zipfile.ZipInfo(k, FIXED)
                zi.external_attr = (0o755 if k.endswith(".sh") else 0o644) << 16
                zi.compress_type = zipfile.ZIP_DEFLATED
                z.writestr(zi, files[k])
        print("exported %s: %d files, input_sha256=%s source_sha256=%s zip_sha256=%s" % (
            a.out, len(files), meta["input_sha256"][:12], meta["source_sha256"][:12], sha(open(a.out, "rb").read())[:12]))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

README = """# %(name)s

A complete Flutter app generated by the Binaa builder, as one project folder: open it in
VS Code and run it, nothing has to be assembled by hand.

Preset: %(preset)s. Library commit: %(sha)s. Package id: %(pkg)s.
Features (resolved, in order): %(features)s
Selected by the blueprint: %(selected)s
Theme: mode=%(mode)s primary=%(primary)s secondary=%(secondary)s card=%(card)s background=%(background)s (empty = the app's default)

## Run it

1. Install Flutter (stable channel) and open this folder in VS Code.
2. `flutter pub get`
3. `flutter run -t lib/main_generated.dart --dart-define-from-file=defines.json`

`defines.json` holds the app's id, name, template, features, theme and `API_BASE_URL`
(%(api)s). Change `API_BASE_URL` there to point the app at another backend.

The entry point is `lib/main_generated.dart`, not `lib/main.dart`: this export carries the
generated app only, so a bare `flutter run` has no target. Everything the app needs is inside
this folder: `packages/core` and `packages/features/*` are this app's own copies, wired as
path dependencies in `pubspec.yaml`.

## Android

    flutter build apk --release -t lib/main_generated.dart --dart-define-from-file=defines.json

For the Play Store:

    flutter build appbundle --release -t lib/main_generated.dart --dart-define-from-file=defines.json

The build above is signed with the debug key, exactly like the platform's own CI build. A
Play Store upload needs your own keystore: set `signingConfig` in
`android/app/build.gradle.kts` and keep the keystore out of version control.

## iOS: open in Xcode, Archive, Upload

The Xcode project is part of this export: `ios/Runner.xcworkspace`.

1. `flutter pub get`, then `cd ios && pod install` (needs CocoaPods).
2. Open `ios/Runner.xcworkspace` in Xcode. Open the workspace, not the `.xcodeproj`: the
   workspace is what carries the CocoaPods targets.
3. Select the `Runner` target, open Signing & Capabilities, and choose your Team. Set a
   bundle identifier of your own (it must be unique in App Store Connect).
4. Product > Archive. When the archive finishes, Organizer > Distribute App >
   App Store Connect > Upload.

An Apple Developer Program membership (paid, yearly) is required for a device build and for
uploading to App Store Connect. Without it the project still builds for a simulator, and
`flutter build ios --no-codesign` still produces an unsigned `.app`, but that file cannot be
installed on a phone or uploaded.

## What is in here

- `lib/` the generated app (`lib/main_generated.dart` is the entry point)
- `packages/` the core and the feature packages this app uses
- `android/`, `ios/` the platform projects
- `defines.json` the build defines the app reads at runtime
- `blueprint.json` the settings this app was generated from
- `build-metadata.json` the inputs, the library commit and the file fingerprints

`blueprint.json` is the app's blueprint. `build-metadata.json` holds the inputs, the library
commit, the catalog sha and two fingerprints: `input_sha256` (the inputs) and `source_sha256`
(every file in this zip except build-metadata.json). The same inputs at the same commit give
the same zip, byte for byte.
"""

main()
