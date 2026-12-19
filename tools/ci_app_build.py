#!/usr/bin/env python3
"""Builds ONE app on a CI machine (Codemagic) from environment variables the platform sets.

  python3 tools/ci_app_build.py android|ios [--dry-run]

Env (all validated like the local runner does): BANNA_APP_ID, BANNA_APP_NAME, BANNA_TEMPLATE,
BANNA_FEATURES (comma list, may be empty), BANNA_THEME_MODE, BANNA_PRIMARY, BANNA_SECONDARY,
API_BASE_URL. Output (kept as Codemagic artifacts):
  android -> android-app.apk (signed with the keystore the build holds; the certificate
  is printed by tools/print_apk_cert.sh)   ios -> ios-app-unsigned.zip (Runner.app, NOT signed:
  it cannot be installed on a device until it is signed with an Apple developer identity).
--dry-run exports and prints the build command, then stops (no Flutter needed)."""
import base64, json, os, re, shutil, subprocess, sys, tempfile, zipfile
from urllib.parse import urlparse

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(HERE, "local_runner"))
from runner import validate  # noqa: E402


def flutter_exe():
    """The flutter launcher on this machine.

    On Windows the launcher is flutter.bat, and CreateProcess does not try PATHEXT,
    so running "flutter" raises FileNotFoundError even when PATH is right (dart
    itself is dart.exe, which is why the earlier steps ran). Callers resolve it
    only when they are about to run it, so --dry-run works without a Flutter SDK.
    """
    for name in ("flutter", "flutter.bat"):
        found = shutil.which(name)
        if found:
            return found
    sys.exit("flutter not found: looked for 'flutter' and 'flutter.bat' on PATH (%s)"
             % (os.environ.get("PATH") or "(PATH is empty)"))


def apply_google_services(app):
    """Put this app's own Firebase config where gradle expects it.

    The exported project ships one shared google-services.json for the shared
    package. Once every generated app carries its own applicationId, that file
    is the wrong client and the google-services plugin fails the build (or,
    worse, ships an app Firebase does not know). The platform registers the
    package ahead of time and sends the matching file as BANNA_GOOGLE_SERVICES
    (base64 of the JSON, so it survives an environment variable).

    Two things are checked here rather than trusted: the package gradle will
    actually build (read from the generated build.gradle.kts, not from the
    metadata) and the package inside the config. A mismatch stops the build."""
    gradle = os.path.join(app, "android", "app", "build.gradle.kts")
    if not os.path.isfile(gradle):
        sys.exit("android/app/build.gradle.kts missing from the export")
    text = open(gradle, encoding="utf-8").read()
    found = re.search(r'^\s*applicationId\s*=\s*"([A-Za-z0-9_.]+)"', text, re.M)
    if not found:
        sys.exit("applicationId is not a literal in build.gradle.kts: the "
                 "generator did not give the app its own package")
    package = found.group(1)
    # The id the platform registered in Firebase has to be the id gradle builds, or the
    # app gets a token for a package nobody registered (or none at all).
    wanted = (os.environ.get("BANNA_PACKAGE_ID", "") or "").strip()
    if wanted and wanted != package:
        sys.exit("build.gradle.kts carries %s but BANNA_PACKAGE_ID is %s: the build would ship a "
                 "package the platform did not register" % (package, wanted))
    raw = (os.environ.get("BANNA_GOOGLE_SERVICES", "") or "").strip()
    target = os.path.join(app, "android", "app", "google-services.json")
    if not raw:
        # No per-app config: the shipped file can still serve this build when it
        # already carries a client for the package (the platform's shared package
        # and the demo packages do). Anything else needs its own config, and the
        # plugin would fail the build anyway, so stop here with the list.
        shipped = []
        try:
            with open(target, encoding="utf-8") as fh:
                for client in (json.load(fh).get("client") or []):
                    info = client.get("client_info") or {}
                    android = info.get("android_client_info") or {}
                    if android.get("package_name"):
                        shipped.append(android["package_name"])
        except Exception:
            shipped = []
        if package in shipped:
            print("[firebase] the shipped google-services.json already has a "
                  "client for " + package)
            return
        sys.exit("no BANNA_GOOGLE_SERVICES for package " + package
                 + " (the shipped file has: " + (", ".join(shipped) or "none") + ")")
    try:
        config = json.loads(base64.b64decode(raw, validate=True))
    except Exception:
        sys.exit("BANNA_GOOGLE_SERVICES is not base64 JSON")
    clients = config.get("client") or []
    packages = []
    for client in clients:
        info = client.get("client_info") or {}
        android = info.get("android_client_info") or {}
        if android.get("package_name"):
            packages.append(android["package_name"])
    if package not in packages:
        sys.exit("google-services.json has no client for package %s (it has: %s)"
                 % (package, ", ".join(packages) or "none"))
    with open(target, "w", encoding="utf-8") as out:
        json.dump(config, out, ensure_ascii=False, indent=2)
    print("[firebase] wrote google-services.json for " + package)


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ("android", "ios"):
        sys.exit("usage: ci_app_build.py android|ios [--dry-run]")
    platform, dry = sys.argv[1], "--dry-run" in sys.argv
    env = os.environ
    # Names and lengths only, never values: this is what tells a build apart
    # from the ones where the signing group silently did not arrive.
    print("[signing] env present: " + ", ".join(
        k + "=" + str(len(env.get(k, "") or "")) for k in
        ("BANNA_KEYSTORE_B64", "BANNA_KEYSTORE_PASSWORD", "BANNA_KEY_ALIAS",
         "BANNA_KEY_PASSWORD", "SIGNING_URL")), flush=True)
    api = env.get("API_BASE_URL", "")
    # The platform sends its own API base, and that base ends in /api/v1: the
    # Android job has always handed exactly this value to the app, and the app
    # normalises any shape to https://host/api/v1/. This check refused the
    # /api/v1 form because the old Codemagic job sent a bare host, so every iOS
    # build died on its first line with "bad API_BASE_URL" before Xcode ran.
    parsed = urlparse(api)
    if (parsed.scheme != "https" or not parsed.netloc
            or parsed.path.rstrip("/") not in ("", "/api/v1")
            or any(c in api for c in " \"'`$;\n")):
        sys.exit("bad API_BASE_URL")
    feats = [f for f in env.get("BANNA_FEATURES", "").split(",") if f]
    req, err = validate({
        "appId": env.get("BANNA_APP_ID", ""), "appName": env.get("BANNA_APP_NAME", ""),
        "blueprint": {"template": env.get("BANNA_TEMPLATE", ""), "features": feats,
                      "themeMode": env.get("BANNA_THEME_MODE", "") or "light",
                      "primaryColor": env.get("BANNA_PRIMARY", ""), "secondaryColor": env.get("BANNA_SECONDARY", ""),
                      "cardColor": env.get("BANNA_CARD", ""), "backgroundColor": env.get("BANNA_BG", "")}})
    if err:
        sys.exit("invalid build input: " + err)
    work = tempfile.mkdtemp()
    zp = os.path.join(work, "src.zip")
    cmd = [sys.executable, os.path.join(ROOT, "tools", "export_source.py"), "--template", req["template"],
           "--app-id", req["appId"], "--app-name", req["appName"], "--out", zp, "--theme-mode", req["themeMode"]]
    if req["features"]:
        cmd += ["--features", ",".join(req["features"])]
    # The app's own package id, when the caller knows it (the platform sends the
    # one registered with Firebase; the self-check sends one that exists in the
    # shipped google-services.json). Without it the export falls back to the
    # canonical app.a<16 hex of sha256(app id)> package, which is derived from the
    # app id alone so a rename cannot change it.
    pkg = env.get("BANNA_PACKAGE_ID", "").strip()
    if pkg:
        if not re.match(r"^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$", pkg) or "banna" in pkg:
            sys.exit("bad BANNA_PACKAGE_ID")
        cmd += ["--package-id", pkg]
    for flag, key in (("--primary", "primaryColor"), ("--secondary", "secondaryColor"),
                      ("--card", "cardColor"), ("--background", "backgroundColor")):
        if req[key]:
            cmd += [flag, req[key]]
    # The exported source carries a ready launch configuration, and the backend url is
    # part of it: whoever opens the folder presses Run and reaches this build's API.
    cmd += ["--api-base-url", api]
    subprocess.run(cmd, cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    src = os.path.join(work, "src")
    with zipfile.ZipFile(zp) as z:
        z.extractall(src)
    # The export is one folder; everything below works from inside it.
    only = os.listdir(src)
    if len(only) == 1 and os.path.isdir(os.path.join(src, only[0])):
        src = os.path.join(src, only[0])
    # The exported source ships with the build as an artifact, so the
    # platform's source card has a real download for every build.
    shutil.copyfile(zp, os.path.join(ROOT, "app-source.zip"))
    meta = json.load(open(os.path.join(src, "build-metadata.json"), encoding="utf-8"))
    bp = json.load(open(os.path.join(src, "blueprint.json"), encoding="utf-8"))["settings"]
    defines = {
        "BANNA_AUTH_MODE": "app", "API_BASE_URL": api, "BANNA_APP_ID": str(meta["app_id"]),
        "BANNA_APP_NAME": str(meta["app_name"]), "BANNA_TEMPLATE": str(bp.get("template", "")),
        "BANNA_FEATURES": ",".join(bp.get("features", [])), "BANNA_THEME_MODE": str(bp.get("themeMode", "light")),
        "BANNA_PRIMARY": str(bp.get("primaryColor", "")), "BANNA_SECONDARY": str(bp.get("secondaryColor", "")),
        "BANNA_CARD": str(bp.get("cardColor", "")), "BANNA_BG": str(bp.get("backgroundColor", "")),
        # The settings the owner chose for the app's features (JSON). Empty
        # keeps every feature on the default its manifest declares.
        "BANNA_FEATURE_SETTINGS": (os.environ.get("BANNA_FEATURE_SETTINGS", "") or "").strip(),
    }
    dp = os.path.join(work, "defines.json")
    json.dump(defines, open(dp, "w", encoding="utf-8"), ensure_ascii=False)
    app = os.path.join(src, "app")
    if not os.path.isdir(os.path.join(app, "android")):
        # The export is one project root: the app itself is the root of the
        # zip, so its android dir sits directly under the extraction folder.
        app = src
    if os.path.isdir(os.path.join(app, "android")):
        apply_google_services(app)
        # Release signing, android only (there is no android dir on the iOS
        # export, and asking for signing there used to fail the build).
        if (os.environ.get("BANNA_KEYSTORE_B64", "").strip()
                or os.environ.get("SIGNING_URL", "").strip()):
            # apply_signing.py prefers the keystore held by the build service
            # and treats the backend's one-time URL as a fallback, so an
            # unreachable API host can no longer stop a build.
            subprocess.run([sys.executable,
                            os.path.join(ROOT, "tools", "apply_signing.py")],
                           cwd=app, check=True)
    # Launcher icons and the iOS display name. The platform serves one zip
    # with every density and the AppIcon set; the name patch is what makes an
    # iPhone show the app's name instead of "Demo App". Best effort: a missing
    # or unreachable bundle warns and the build continues with what the
    # generator produced, because branding must never cost the customer the
    # build. The printed lines are the record of what it did.
    branding = subprocess.run([sys.executable,
                               os.path.join(ROOT, "tools", "apply_icon.py")],
                              cwd=app, check=False, capture_output=True, text=True)
    for line in (branding.stdout or "").splitlines():
        print("[branding] " + line)
    for line in (branding.stderr or "").splitlines():
        print("[branding] " + line)
    if branding.returncode != 0:
        print("[branding] WARNING: the icon/name step did not finish cleanly "
              "(exit %d); continuing with the generated branding." % branding.returncode)
    artifact = (env.get("BANNA_ARTIFACT", "apk") or "apk").strip().lower()
    if artifact not in ("apk", "aab"):
        sys.exit("bad BANNA_ARTIFACT")
    if platform == "android":
        if artifact == "aab":
            build = ["flutter", "build", "appbundle", "--release", "-t", "lib/main_generated.dart", "--dart-define-from-file=" + dp]
        else:
            build = ["flutter", "build", "apk", "--release", "-t", "lib/main_generated.dart", "--dart-define-from-file=" + dp]
    else:
        build = ["flutter", "build", "ios", "--release", "--no-codesign", "-t", "lib/main_generated.dart",
                 "--dart-define-from-file=" + dp]
    print("build command:", " ".join(build))
    if dry:
        print("dry run: stopping before the build; defines:", json.dumps(defines, ensure_ascii=False))
        return
    # Every flutter call in this file goes through the resolved launcher: the bare
    # name does not start on Windows, where the launcher is flutter.bat.
    flutter = flutter_exe()
    print("flutter:", flutter)
    build[0] = flutter
    subprocess.run([flutter, "pub", "get"], cwd=app, check=True)
    subprocess.run(build, cwd=app, check=True)
    if platform == "android":
        if artifact == "aab":
            shutil.copyfile(os.path.join(app, "build/app/outputs/bundle/release/app-release.aab"), os.path.join(ROOT, "android-app.aab"))
            print("OK android-app.aab")
        else:
            shutil.copyfile(os.path.join(app, "build/app/outputs/flutter-apk/app-release.apk"), os.path.join(ROOT, "android-app.apk"))
            print("OK android-app.apk")
    else:
        runner = os.path.join(app, "build/ios/iphoneos/Runner.app")
        if not os.path.isdir(runner):
            sys.exit("Runner.app missing")
        out = os.path.join(ROOT, "ios-app-unsigned")
        shutil.make_archive(out, "zip", os.path.dirname(runner), "Runner.app")
        print("OK ios-app-unsigned.zip (unsigned)")
    # Last, so the app is ready first and nothing here can fail the build.
    publish_web_preview(app, flutter, dp)


def publish_web_preview(app, flutter, dp):
    """A browser preview at /s/<appId>/, built after the app itself is ready.

    Never at the app's cost: this runs last, and anything that goes wrong here
    only means the preview is not available. An app using a plugin the browser
    cannot run fails this step and keeps its APK, which is the whole point of
    doing it here instead of in the build."""
    root = (os.environ.get("BANNA_PREVIEW_ROOT", "") or "").strip()
    app_id = (os.environ.get("BANNA_APP_ID", "") or "").strip()
    if not root or not app_id:
        print("[preview] no preview root configured; skipping the web build")
        return
    target = os.path.join(root, app_id)
    print("[preview] building the web target for " + target)
    run = subprocess.run(
        [flutter, "build", "web", "--release", "-t", "lib/main_generated.dart",
         "--dart-define-from-file=" + dp],
        cwd=app, capture_output=True, text=True)
    for line in (run.stdout or "").splitlines():
        print("[preview] " + line)
    for line in (run.stderr or "").splitlines():
        print("[preview] " + line)
    if run.returncode != 0:
        print("[preview] NOT AVAILABLE: the web build failed (exit %d). The app "
              "uses something the browser cannot run; the build above is "
              "unaffected." % run.returncode)
        return
    built = os.path.join(app, "build", "web")
    if not os.path.isdir(built):
        print("[preview] NOT AVAILABLE: the web build reported success but "
              "build/web is missing")
        return
    # Copied beside the target and swapped in, so a browser never reads a
    # half-written preview.
    staging = target + ".new"
    shutil.rmtree(staging, ignore_errors=True)
    shutil.copytree(built, staging)
    shutil.rmtree(target, ignore_errors=True)
    os.replace(staging, target)
    print("[preview] OK published to " + target)


if __name__ == "__main__":
    main()
