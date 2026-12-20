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

# The layout of the zip this script writes lives in one module, so every reader
# imports it instead of guessing at paths.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import export_layout as layout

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
    # One canonical root: on Windows os.path.join(tmp, "app/lib") mixes separators,
    # the walk then yields "…\\app/lib\\host\\x.dart" while the imports resolve to
    # "…\\app\\lib\\host\\x.dart", nothing matches, and every file but the entry point
    # is deleted. Keep every path built here in the same form as the walk's.
    lib = os.path.normpath(os.path.join(tmp, "app", "lib"))
    seen, stack = set(), [os.path.normpath(os.path.join(lib, "main_generated.dart"))]
    while stack:
        f = stack.pop()
        if f in seen or not os.path.isfile(f):
            continue
        seen.add(f)
        for t in IMPORT.findall(open(f, encoding="utf-8").read()):
            if t.startswith("package:banna_app/"):
                stack.append(os.path.normpath(os.path.join(lib, t[len("package:banna_app/"):])))
            elif not t.startswith(("package:", "dart:")):
                stack.append(os.path.normpath(os.path.join(os.path.dirname(f), t)))
    removed = []
    for d, dirs, fs in os.walk(lib, topdown=False):
        for f in fs:
            p = os.path.join(d, f)
            if p not in seen:
                removed.append(os.path.relpath(p, lib).replace(os.sep, "/"))
                os.remove(p)
        if not os.listdir(d):
            os.rmdir(d)
    return sorted(removed)

# What the generated entry point names, and where it comes from. A strip or a
# prune that drops one of these used to surface only as "Method not found:
# 'GeneratedApp'" in the Dart compile, minutes later and on another machine, so
# the export checks its own entry point before it writes a zip.
ENTRY = {
    "api_base.dart": ["apiBaseWithVersion"],
    "generated/registry.g.dart": ["buildRegistry", "composedFeatureIds"],
    "host/feature_hooks.g.dart": ["themeModeConfigFor"],
    "host/generated_app.dart": ["GeneratedApp"],
    "host/generated_config.dart": ["GeneratedConfig"],
    "host/registry_env.dart": ["RegistryEnv"],
}


def declares(text, name):
    """True when `name` is declared at the top level of this file."""
    n = re.escape(name)
    pats = [r"^\s*(?:abstract\s+|base\s+|final\s+|sealed\s+|interface\s+)*(?:class|enum|mixin|typedef)\s+" + n + r"\b",
            r"^\s*(?:const|final|var|late)\s+(?:[A-Za-z_][\w<>, ?]*\s+)?" + n + r"\s*=",
            r"^\s*[A-Za-z_][\w<>, ?]*\s+" + n + r"\s*\("]
    return any(re.search(x, text, re.M) for x in pats)


def entry_problems(lib):
    """Everything the exported entry point needs and the tree no longer has."""
    main = os.path.join(lib, "main_generated.dart")
    if not os.path.isfile(main):
        return ["lib/main_generated.dart is missing from the export"]
    problems = []
    for t in IMPORT.findall(open(main, encoding="utf-8").read()):
        if t.startswith("package:banna_app/"):
            f = os.path.join(lib, t[len("package:banna_app/"):])
        elif t.startswith(("package:", "dart:")):
            continue
        else:
            f = os.path.normpath(os.path.join(os.path.dirname(main), t))
        if not os.path.isfile(f):
            problems.append("lib/%s is imported by main_generated.dart and is not in the export"
                            % os.path.relpath(f, lib).replace(os.sep, "/"))
    for rel, symbols in ENTRY.items():
        p = os.path.join(lib, rel)
        if not os.path.isfile(p):
            problems.append("lib/%s is missing" % rel)
            continue
        text = open(p, encoding="utf-8").read()
        for sym in symbols:
            if not declares(text, sym):
                problems.append("lib/%s does not declare %s" % (rel, sym))
    return problems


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


def _drop_class(text, name):
    """Remove `class <name> ... { ... }` and the doc comment above it."""
    m = re.search(r"\n(?:///[^\n]*\n)*class " + re.escape(name) + r"\b", text)
    if not m:
        return text
    i = text.find("{", m.end())
    depth, j = 0, i
    while j < len(text):
        if text[j] == "{":
            depth += 1
        elif text[j] == "}":
            depth -= 1
            if depth == 0:
                break
        j += 1
    return text[: m.start()] + text[j + 1 :]


def strip_platform_brand(tmp):
    """A customer's app never wears the platform's name. The two places that
    carried it are builder UI that the export pulled in by import: the badge
    widget and the preview banner line. Both are unreachable in a generated app,
    so they leave with the platform name."""
    touched = []
    pui = os.path.join(tmp, "app/lib/ui/pui.dart")
    if os.path.isfile(pui):
        t = open(pui, encoding="utf-8").read()
        n = _drop_class(t, "PuiBrand")
        if n != t:
            open(pui, "w", encoding="utf-8").write(n)
            touched.append("dropped PuiBrand from app/lib/ui/pui.dart")
    shell = os.path.join(tmp, "app/lib/shell/preview_shell.dart")
    if os.path.isfile(shell):
        t = open(shell, encoding="utf-8").read()
        n = re.sub(r"(?:^///[^\n]*\n)*^const String previewDataNotice =\s*\n?[^;]*;\n", "", t, flags=re.M)
        if n != t:
            open(shell, "w", encoding="utf-8").write(n)
            touched.append("dropped previewDataNotice from app/lib/shell/preview_shell.dart")
    return touched


def platform_name_hits(root):
    """Every exported Dart file that still names the platform. A generated app
    must carry the customer's brand only, so this is a hard stop, not a warning.
    Library tests that assert the platform name's absence are dropped instead:
    they are the library's own tests, not the app's code."""
    hits = []
    for d, _, fs in os.walk(root):
        for f in fs:
            if not f.endswith(".dart"):
                continue
            if os.sep + "test" + os.sep in d + os.sep:
                continue
            p = os.path.join(d, f)
            try:
                t = open(p, encoding="utf-8").read()
            except UnicodeDecodeError:
                continue
            if "\u0628\u064e\u0646\u0651\u0627\u0621" in t or "بَنّاء" in t:
                hits.append(os.path.relpath(p, root))
    return hits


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
    # `FakeXRepository.demo()` is a named constructor: without the optional
    # `.name` the fallback stayed in the export and the file it points at was
    # already deleted, so a preset that carries `orders` would not compile.
    call = re.compile(r"(?:const\s+)?Fake\w*Repository(?:\.\w+)?\((?:[^()]|\([^()]*\))*\)")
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
    ap.add_argument("--app-name", default="")
    ap.add_argument("--package-id", default="")
    ap.add_argument("--out", required=True)
    ap.add_argument("--blueprint", default="")
    ap.add_argument("--features", default="")
    ap.add_argument("--theme-mode", default="light")
    ap.add_argument("--primary", default="")
    ap.add_argument("--secondary", default="")
    ap.add_argument("--card", default="")
    ap.add_argument("--background", default="")
    ap.add_argument("--api-base-url", default="")
    a = ap.parse_args()
    if a.api_base_url and not a.api_base_url.startswith("https://"):
        sys.exit("--api-base-url must be an https:// url")
    # The brand travels with the source: blueprint.json is the source of truth,
    # the command line only overrides it.
    if a.blueprint:
        bp_in = json.load(open(a.blueprint, encoding="utf-8"))
        a.app_name = a.app_name or bp_in.get("name", "")
        st = bp_in.get("settings", {})
        a.package_id = a.package_id or st.get("packageId", "")
        a.theme_mode = a.theme_mode or st.get("themeMode", "light")
        a.primary = a.primary or st.get("primaryColor", "")
        a.secondary = a.secondary or st.get("secondaryColor", "")
        a.card = a.card or st.get("cardColor", "")
        a.background = a.background or st.get("backgroundColor", "")
    if not a.app_name.strip():
        sys.exit("no brand: an export needs the app's own name (blueprint.json or --app-name). "
                 "A customer app never falls back to the platform name.")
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
        pruned = prune(tmp)
        pkg = sh([BASH, "tools/gen_app.sh", a.app_id, a.app_name, preset, a.package_id], tmp).strip()
        pkg = pkg.split("package=")[-1].strip()

        settings = {"template": preset, "features": [x for x in selected.split(",") if x],
                    "themeMode": a.theme_mode, "primaryColor": a.primary, "secondaryColor": a.secondary,
                    "cardColor": a.card, "backgroundColor": a.background}
        if a.package_id:
            settings["packageId"] = a.package_id
        blueprint = {"name": a.app_name, "settings": settings}
        bp = json.dumps(blueprint, ensure_ascii=False, sort_keys=True, indent=2) + "\n"
        folder = folder_name(a.app_name, a.app_id)
        readme = README % {"folder": folder, "name": a.app_name, "preset": preset, "features": ",".join(ids), "pkg": pkg,
                           "mode": a.theme_mode, "primary": a.primary, "secondary": a.secondary,
                           "card": a.card, "background": a.background,
                           "sha": head[:7], "selected": selected}
        demo = strip_demo(tmp)
        brand = strip_platform_brand(tmp)
        for part in ("app", "core", "features"):
            base = os.path.join(tmp, part)
            for d, _, fs in os.walk(base):
                if os.sep + "test" + os.sep not in d + os.sep:
                    continue
                for f in fs:
                    p = os.path.join(d, f)
                    if f.endswith(".dart"):
                        try:
                            if "بَنّاء" in open(p, encoding="utf-8").read():
                                os.remove(p)
                        except UnicodeDecodeError:
                            pass
        hits = []
        for part in ("app", "core", "features"):
            hits += platform_name_hits(os.path.join(tmp, part))
        if hits:
            sys.exit("platform name still in the export: " + ", ".join(hits[:5]))
        root = flatten(tmp)
        problems = entry_problems(os.path.join(root, "lib"))
        if problems:
            sys.exit("the exported entry point is broken, so no zip was written:\n  " + "\n  ".join(problems))
        files = {}
        for d, dirs, fs in os.walk(root):
            dirs.sort()
            for f in sorted(fs):
                p = os.path.join(d, f)
                files[os.path.relpath(p, root).replace(os.sep, "/")] = open(p, "rb").read()
        # The library's own google-services.json belongs to the library's
        # package id, not this app's. Shipping it makes a local build fail with
        # "no matching client for package_name", so the export carries none and
        # the README says exactly where to get the app's file.
        for k in [k for k in files if k.endswith("google-services.json")]:
            del files[k]
        files["README.md"] = (README_SHORT % {
            "name": a.app_name, "folder": folder}).encode()
        files["blueprint.json"] = bp.encode()
        files["README-EXPORT.md"] = readme.encode()
        # The customer edits this project, so it ships with a map of where
        # things are: real paths, not a description (Ahmed, 14 Dec 2026).
        files["GUIDE.md"] = (GUIDE % {
            "name": a.app_name, "preset": preset, "appid": a.app_id,
            "features": ", ".join(ids)}).encode()
        # Pressing Run in VS Code has to work with nothing chosen or pasted, so the
        # export carries the launch configuration the CI itself uses: the generated
        # entry point plus every define this app was built with.
        defines = ["BANNA_AUTH_MODE=app", "BANNA_APP_ID=%s" % a.app_id, "BANNA_APP_NAME=%s" % a.app_name,
                   "BANNA_TEMPLATE=%s" % preset, "BANNA_FEATURES=%s" % selected,
                   "BANNA_THEME_MODE=%s" % a.theme_mode, "BANNA_PRIMARY=%s" % a.primary,
                   "BANNA_SECONDARY=%s" % a.secondary, "BANNA_CARD=%s" % a.card, "BANNA_BG=%s" % a.background]
        if a.api_base_url:
            defines.insert(1, "API_BASE_URL=%s" % a.api_base_url)
        launch = {"version": "0.2.0", "configurations": [{
            "name": a.app_name or a.app_id, "type": "dart", "request": "launch",
            "program": "lib/main_generated.dart",
            "args": ["--dart-define=" + d for d in defines]}]}
        files[".vscode/launch.json"] = (json.dumps(launch, ensure_ascii=False, indent=2) + "\n").encode()
        inputs = {"library_sha": head, "catalog_sha": catalog, "preset": preset, "features": ids, "app_id": a.app_id,
                  "app_name": a.app_name,
                  "theme": {"mode": a.theme_mode, "primary": a.primary, "secondary": a.secondary,
                            "card": a.card, "background": a.background}}
        src = hashlib.sha256()
        for k in sorted(files):
            src.update(k.encode() + b"\0" + sha(files[k]).encode() + b"\n")
        meta = {"schema": 1, **inputs, "package_id": pkg, "pruned_app_lib": pruned,
                "input_sha256": sha(json.dumps(inputs, sort_keys=True, ensure_ascii=False).encode()),
                "source_sha256": src.hexdigest(), "file_count": len(files) + 1,
                "not_included": ["pubspec.lock (pub get resolves it)", "api base url (build-time define)",
                                 "tests", "google-services.json (the app's own, from Firebase)"]}
        files[layout.META] = (json.dumps(meta, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode()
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


GUIDE = """# دليل التعديل والتشغيل: %(name)s

هذا المشروع كامل: تطبيق Flutter + كل الحزم اللي بيستخدمها (تحت `packages/`).
الملف ده بيقولك تفتح فين، وتعدّل فين، وتمشي إزاي.

- نوع التطبيق: %(preset)s
- معرّف التطبيق: %(appid)s
- المزايا المتجمّعة: %(features)s

## ١. تشغيل المشروع

افتح مجلد المشروع في VS Code واضغط Run: ملف `.vscode/launch.json` جاهز ومشغّل
`lib/main_generated.dart` ومعاه كل قيم التطبيق، فمش محتاج تختار أو تلصق حاجة.

من التيرمنال (نفس القيم):

    flutter pub get
    flutter run -t lib/main_generated.dart

وللبناء النهائي شوف `README-EXPORT.md`.

## ٢. خريطة الملفات (المسارات الحقيقية)

| عايز تعدّل إيه | الملف |
| --- | --- |
| اسم التطبيق، اللون الأساسي والثانوي، الوضع فاتح/غامق | `lib/host/generated_config.dart` (بيقرأ قيم البناء) و`.vscode/launch.json` |
| عنوان السيرفر | `lib/api_base.dart` + القيمة `API_BASE_URL` في `launch.json` |
| هيكل التطبيق: التابات والمسارات وبداية التشغيل | `lib/host/generated_app.dart` |
| ربط ميزة بميزة (مثال: صنف اتضاف للسلة، الطلب اتسجل) | `lib/connectors/` |
| قائمة المزايا المركّبة في التطبيق | `lib/generated/registry.g.dart` |
| كود الربط المولَّد | `lib/host/feature_hooks.g.dart` (ملف مولَّد، لا يُعدّل يدويًا) |
| الثيم والتصميم | `lib/design/` و`assets/design/` |
| أساسيات مشتركة: عميل الـAPI، الثيم، الأدوات | `packages/core/lib/src/` |
| كل ميزة على حدة | `packages/features/<اسم الميزة>/` |
| شاشات الميزة | `packages/features/<اسم الميزة>/lib/src/presentation/screens/` |
| حالة الميزة (Cubit) | `packages/features/<اسم الميزة>/lib/src/presentation/cubit/` |
| الكيانات والعقود | `packages/features/<اسم الميزة>/lib/src/domain/` |
| نداءات السيرفر | `packages/features/<اسم الميزة>/lib/src/data/repositories/` |

## ٣. أمثلة عملية

### أغيّر اسم التطبيق أو ألوانه
عدّل `BANNA_APP_NAME` و`BANNA_PRIMARY` و`BANNA_SECONDARY` في
`.vscode/launch.json`. نفس القيم موجودة كافتراضي في
`lib/host/generated_config.dart`.

### أوصّل التطبيق بسيرفر تاني
حدّد `API_BASE_URL` في `.vscode/launch.json`. أي شكل مقبول
(`https://host` أو `https://host/` أو `https://host/api/v1`) لأن
`lib/api_base.dart` بيوحّدها كلها لنفس المسار.

### أعدّل شكل شاشة
الشاشات في `packages/features/<اسم الميزة>/lib/src/presentation/screens/`.
الألوان والخطوط بتيجي من الثيم (في `packages/core/lib/src/theme/`) مش مكتوبة
جوه الشاشة، فتغيير الثيم بيغيّر كل الشاشات مرة واحدة.

### أغيّر منين الميزة بتجيب بياناتها
كل ميزة عندها repository في `packages/features/<اسم الميزة>/lib/src/data/repositories/`:
ملف `spring_boot_..._repository.dart` بيتكلم مع السيرفر، وملف
`fake_..._repository.dart` بيانات تجريبية للتشغيل من غير سيرفر. تعدّل هناك، أو
تعمل repository جديد وتوصّله من `lib/src/<اسم الميزة>_feature.dart`.

### أضيف شاشة جديدة لميزة موجودة
1. اعمل الشاشة في `packages/features/<اسم الميزة>/lib/src/presentation/screens/`.
2. سجّل مسارها في `routes` جوه `packages/features/<اسم الميزة>/lib/src/<اسم الميزة>_feature.dart`.
3. لو محتاجة تاب في الشريط السفلي، التابات متعرّفة في `lib/host/generated_app.dart`.

## ٤. اللي مش موجود في النسخة دي

- **مفيش باك إند**: التطبيق بيتكلم مع سيرفر المنصة. تشغيل السيرفر على جهازك
  باقة منفصلة.
- **google-services.json** (Firebase) مش مرفق: هاته من مشروع Firebase بتاع
  التطبيق نفسه، الخطوات في `README-EXPORT.md`.
- **الاختبارات و`pubspec.lock`**: `flutter pub get` بيجيب الاعتماديات.

## ٥. قبل ما تبني نسخة للناس

1. `flutter pub get` من غير أخطاء.
2. `flutter analyze` نضيف.
3. بناء APK وتجربة: تسجيل حساب، إضافة صنف/خدمة، إتمام طلب أو حجز، وتسجيل خروج.
4. ملف `google-services.json` بتاع التطبيق في `android/app/`.
"""

# The first file the recipient opens. The template's own README says "a new
# Flutter project", which tells a customer nothing: this one answers the five
# questions he actually asked (where to open it, where the screens are, where
# the colours are, how to build, how to point it at another backend) in one
# page, and sends him to GUIDE.md for the rest.
README_SHORT = """# %(name)s — سورس التطبيق

المشروع ده كامل: تطبيق Flutter وكل الحزم اللي بيستخدمها تحت `packages/`.
الصفحة دي بتقولك تبدأ منين، والتفاصيل الأعمق في `GUIDE.md`.

## ١. افتح المشروع
- فك الضغط وافتح مجلد `%(folder)s` في VS Code.
- اضغط Run: ملف `.vscode/launch.json` جاهز، بيشغّل `lib/main_generated.dart` ومعاه قيم التطبيق.
- أو من التيرمنال:

      flutter pub get
      flutter run -t lib/main_generated.dart

- محتاج Flutter نسخة stable.

## ٢. تعدّل الشاشات
- شاشات أي ميزة: `packages/features/<اسم الميزة>/lib/src/presentation/screens/`
- شكل التطبيق نفسه (التابات والمسارات وبداية التشغيل): `lib/host/generated_app.dart`
- المزايا المركّبة في التطبيق: `lib/generated/registry.g.dart`

## ٣. الألوان والهوية
- الثيم كله في مكان واحد: `packages/core/lib/src/theme/` — تغييره بيغيّر كل الشاشات مرة واحدة.
- اسم التطبيق واللون الأساسي والثانوي والوضع فاتح/غامق: في `.vscode/launch.json`
  (`BANNA_APP_NAME` و`BANNA_PRIMARY` و`BANNA_SECONDARY` و`BANNA_THEME_MODE`).
- الأيقونة والصور: `android/app/src/main/res/` و`assets/design/`.

## ٤. تبني وتشغّل
- للتجربة: `flutter run -t lib/main_generated.dart`
- نسخة للتوزيع: `flutter build apk --release -t lib/main_generated.dart`
- لازم تحط `google-services.json` بتاع تطبيقك في `android/app/` قبل البناء. الملف مش
  موجود هنا لأنه بيخص تطبيقك، وبتجيبه من مشروع Firebase بتاعك (Project settings ← تطبيق أندرويد).
- الأوامر كاملة بقيمها: `README-EXPORT.md`.

## ٥. تغيّر الباك إند
- عنوان السيرفر: `API_BASE_URL` في `.vscode/launch.json`، والافتراضي في `lib/api_base.dart`.
- نداءات كل ميزة للسيرفر: `packages/features/<اسم الميزة>/lib/src/data/repositories/`
  (ملف `spring_boot_...` للسيرفر، و`fake_...` بيانات تجريبية تشغّل التطبيق من غيره).

## خريطة كاملة
`GUIDE.md` فيه جدول بكل ملف وأمثلة لكل تعديل.
"""

README = """# %(name)s: source export

Folder: `%(folder)s/` holds the whole project: unzip it and open that folder.

Preset: %(preset)s. Library commit: %(sha)s. Package id: %(pkg)s.
Features (resolved, in order): %(features)s
Selected by the blueprint: %(selected)s
Theme: mode=%(mode)s primary=%(primary)s secondary=%(secondary)s card=%(card)s background=%(background)s (empty = default)

`GUIDE.md` is the map of the project: which real file to open to change the
name, the colours, the backend address, a screen or a feature's data layer, and
how to run it. `blueprint.json` is the app's blueprint. `build-metadata.json` holds the inputs, the
library commit, the catalog sha and two fingerprints: `input_sha256` (the inputs) and
`source_sha256` (every file in this zip except build-metadata.json). The same inputs at the
same commit give the same zip.

## Build

This zip is one Flutter project: `pubspec.yaml`, `lib/`, `android/` and `packages/`
(the core and the features this app uses) all live in this folder. Open the folder in
VS Code and press Run: `.vscode/launch.json` already points at the generated entry point
(`lib/main_generated.dart`) and passes this app's defines, so there is nothing to choose
or paste. There is no `lib/main.dart` in an export, so a bare `flutter run` with no launch
configuration has no target to start.

If this export was not given a backend url, the launch configuration has no
`API_BASE_URL` and you add `--dart-define=API_BASE_URL=<your backend url>` to it.

## Firebase: google-services.json

This zip carries no `android/app/google-services.json` on purpose. That file belongs to
this app's own package id (`%(pkg)s`), and the library it was exported from carries a
different app's copy; shipping that one makes the build stop with a package-name mismatch.

Get the app's file from its Firebase project (Project settings > Your apps > the Android
app whose package name is `%(pkg)s`) and put it at `android/app/google-services.json`
before any build or run. A local build needs it: the `google-services` Gradle plugin fails
without it.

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

if __name__ == "__main__":
    main()
