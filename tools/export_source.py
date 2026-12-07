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

def folder_name(app_name, app_id):
    """The single folder every file of the export sits under: a valid Flutter
    project folder name, so the zip opens as one project in an editor."""
    slug = re.sub(r"[^a-z0-9-]+", "-", (app_name or "").strip().lower())
    slug = re.sub(r"-+", "-", slug).strip("-")
    if not slug:
        slug = "banna-app-" + re.sub(r"[^a-zA-Z0-9]", "", app_id or "")[:8]
    return slug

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


def _drop_fake_branches(text):
    """`if (x is FakeRepo) { ... }` is preview plumbing: the branch only runs on the
    demo repository, so it goes with it."""
    pat = re.compile(r"[ \t]*if\s*\([^;{}]*\bis\s+(?:const\s+)?Fake\w*Repository\b[^;{}]*\)\s*\{")
    while True:
        m = pat.search(text)
        if not m:
            return text
        depth, j = 0, m.end() - 1
        while j < len(text):
            if text[j] == "{":
                depth += 1
            elif text[j] == "}":
                depth -= 1
                if depth == 0:
                    break
            j += 1
        text = text[: m.start()] + text[j + 1 :]


def strip_demo(tmp):
    """A generated app talks to the backend. The `fake_*_repository.dart` files are
    the preview fixtures the builder's own preview runs on; in a customer's source
    they are demo data sitting inside a real app, so the export drops them, drops the
    imports and exports that named them, and stops each feature's fallback from
    pointing at a file that is no longer there."""
    feats = os.path.join(tmp, "features")
    touched = []
    for d, _, fs in os.walk(feats):
        for f in fs:
            if re.match(r"fake_.*_repository\.dart$", f):
                os.remove(os.path.join(d, f))
                touched.append(os.path.relpath(os.path.join(d, f), tmp))
    dead = re.compile(r"^\s*(?:import|export)\s+['\"][^'\"]*fake_[a-z0-9_]*\.dart['\"];\s*\n", re.M)
    call = re.compile(r"(?:const\s+)?Fake\w*Repository\((?:[^()]|\([^()]*\))*\)")
    throw = "(throw StateError('no demo data in a generated app: the host must pass a repository'))"
    for d, _, fs in os.walk(feats):
        for f in fs:
            if not f.endswith(".dart"):
                continue
            p = os.path.join(d, f)
            t = open(p, encoding="utf-8").read()
            n = dead.sub("", t)
            n = call.sub(throw, n)
            n = _drop_fake_branches(n)
            if n != t:
                open(p, "w", encoding="utf-8").write(n)
                touched.append("patched " + os.path.relpath(p, tmp))
    for d, _, fs in os.walk(feats):
        if os.sep + "test" not in d:
            continue
        for f in fs:
            p = os.path.join(d, f)
            if f.endswith(".dart") and "Fake" in open(p, encoding="utf-8").read():
                os.remove(p)
                touched.append("removed " + os.path.relpath(p, tmp))
    return touched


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
    ap.add_argument("--strip-demo", action="store_true")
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
        folder = folder_name(a.app_name, a.app_id)
        readme = README % {"folder": folder, "name": a.app_name, "preset": preset, "features": ",".join(ids), "pkg": pkg,
                           "mode": a.theme_mode, "primary": a.primary, "secondary": a.secondary,
                           "card": a.card, "background": a.background,
                           "sha": head[:7], "selected": selected}
        demo = strip_demo(tmp) if a.strip_demo else []
        root = flatten(tmp)
        files = {}
        for d, dirs, fs in os.walk(root):
            dirs.sort()
            for f in sorted(fs):
                p = os.path.join(d, f)
                files[os.path.relpath(p, root).replace(os.sep, "/")] = open(p, "rb").read()
        files["blueprint.json"] = bp.encode()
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
                # Every entry, build-metadata.json included, sits under the one
                # folder: nothing lands on the archive root.
                zi = zipfile.ZipInfo(folder + "/" + k, FIXED)
                zi.external_attr = (0o755 if k.endswith(".sh") else 0o644) << 16
                zi.compress_type = zipfile.ZIP_DEFLATED
                z.writestr(zi, files[k])
        if demo:
            print("demo data removed: %d files/patches" % len(demo))
        print("exported %s: %d files, input_sha256=%s source_sha256=%s zip_sha256=%s" % (
            a.out, len(files), meta["input_sha256"][:12], meta["source_sha256"][:12], sha(open(a.out, "rb").read())[:12]))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

README = """# %(name)s: source export

Folder: `%(folder)s/` holds the whole project: unzip it and open that folder.

Preset: %(preset)s. Library commit: %(sha)s. Package id: %(pkg)s.
Features (resolved, in order): %(features)s
Selected by the blueprint: %(selected)s
Theme: mode=%(mode)s primary=%(primary)s secondary=%(secondary)s card=%(card)s background=%(background)s (empty = default)

`blueprint.json` is the app's blueprint. `build-metadata.json` holds the inputs, the
library commit, the catalog sha and two fingerprints: `input_sha256` (the inputs) and
`source_sha256` (every file in this zip except build-metadata.json). The same inputs at the
same commit give the same zip.

## Build

This zip is one Flutter project: `pubspec.yaml`, `lib/`, `android/` and `packages/`
(the core and the features this app uses) all live in this folder. Open the folder in
VS Code and run from here; nothing has to be assembled by hand.

    flutter pub get
    flutter build apk --release -t lib/main_generated.dart \\
      --dart-define=BANNA_AUTH_MODE=app \\
      --dart-define=API_BASE_URL=<your backend url> \\
      --dart-define=BANNA_APP_ID=<app id> \\
      --dart-define=BANNA_APP_NAME="<app name>" \\
      --dart-define=BANNA_TEMPLATE=%(preset)s \\
      --dart-define=BANNA_FEATURES=%(selected)s \\
      --dart-define=BANNA_THEME_MODE=%(mode)s \\
      --dart-define=BANNA_PRIMARY=%(primary)s \\
      --dart-define=BANNA_SECONDARY=%(secondary)s \
      --dart-define=BANNA_CARD=%(card)s \
      --dart-define=BANNA_BG=%(background)s

The builder app (lib/main.dart and its pages) is not part of this export.
Release signing is not set up here (debug signing, like the CI build).
Design files live under `lib/design` and `assets/design`.
"""

main()
