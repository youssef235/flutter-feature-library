#!/usr/bin/env python3
"""Builds ONE app on a CI machine (Codemagic) from environment variables the platform sets.

  python3 tools/ci_app_build.py android|ios [--dry-run]

Env (all validated like the local runner does): BANNA_APP_ID, BANNA_APP_NAME, BANNA_TEMPLATE,
BANNA_FEATURES (comma list, may be empty), BANNA_THEME_MODE, BANNA_PRIMARY, BANNA_SECONDARY,
API_BASE_URL, BANNA_ARTIFACT (apk|aab, android only; empty means apk) and
SIGNING_URL (optional one-time signing material from the backend). Output (kept as Codemagic artifacts):
  android -> android-app.apk (debug-signed)      ios -> ios-app-unsigned.zip (Runner.app, NOT signed:
  it cannot be installed on a device until it is signed with an Apple developer identity).
--dry-run exports and prints the build command, then stops (no Flutter needed)."""
import json, os, shutil, subprocess, sys, tempfile, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(HERE, "local_runner"))
from runner import validate  # noqa: E402


def normalize_artifact(value, platform):
    """apk (default) or aab; an aab is an Android artifact only."""
    artifact = (value or "apk").strip().lower()
    if artifact not in ("apk", "aab"):
        raise SystemExit("bad BANNA_ARTIFACT: must be apk or aab")
    if artifact == "aab" and platform != "android":
        raise SystemExit("an aab is an Android artifact; use apk or ios")
    return artifact


def build_command(platform, artifact, defines_path):
    """The flutter command for one platform and artifact."""
    if platform == "android":
        target = "appbundle" if artifact == "aab" else "apk"
        return ["flutter", "build", target, "--release", "-t",
                "lib/main_generated.dart",
                "--dart-define-from-file=" + defines_path]
    return ["flutter", "build", "ios", "--release", "--no-codesign", "-t",
            "lib/main_generated.dart", "--dart-define-from-file=" + defines_path]


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ("android", "ios"):
        sys.exit("usage: ci_app_build.py android|ios [--dry-run]")
    platform, dry = sys.argv[1], "--dry-run" in sys.argv
    env = os.environ
    artifact = normalize_artifact(env.get("BANNA_ARTIFACT", ""), platform)
    signing_url = env.get("SIGNING_URL", "").strip()
    api = env.get("API_BASE_URL", "")
    if not api.startswith("https://") or "/api/v1" in api or any(c in api for c in " \"'`$;"):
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
    for flag, key in (("--primary", "primaryColor"), ("--secondary", "secondaryColor"),
                      ("--card", "cardColor"), ("--background", "backgroundColor")):
        if req[key]:
            cmd += [flag, req[key]]
    subprocess.run(cmd, cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    src = os.path.join(work, "src")
    with zipfile.ZipFile(zp) as z:
        z.extractall(src)
    meta = json.load(open(os.path.join(src, "build-metadata.json"), encoding="utf-8"))
    bp = json.load(open(os.path.join(src, "blueprint.json"), encoding="utf-8"))["settings"]
    defines = {
        "BANNA_AUTH_MODE": "app", "API_BASE_URL": api, "BANNA_APP_ID": str(meta["app_id"]),
        "BANNA_APP_NAME": str(meta["app_name"]), "BANNA_TEMPLATE": str(bp.get("template", "")),
        "BANNA_FEATURES": ",".join(bp.get("features", [])), "BANNA_THEME_MODE": str(bp.get("themeMode", "light")),
        "BANNA_PRIMARY": str(bp.get("primaryColor", "")), "BANNA_SECONDARY": str(bp.get("secondaryColor", "")),
        "BANNA_CARD": str(bp.get("cardColor", "")), "BANNA_BG": str(bp.get("backgroundColor", "")),
    }
    dp = os.path.join(work, "defines.json")
    json.dump(defines, open(dp, "w", encoding="utf-8"), ensure_ascii=False)
    app = os.path.join(src, "app")
    if signing_url:
        # Same script the Actions workflow uses: redeem once, write the
        # keystore, patch the generated gradle to sign the release. A failed
        # redeem stops the build instead of shipping a debug-signed artifact.
        subprocess.run([sys.executable, os.path.join(ROOT, "tools", "apply_signing.py")],
                       cwd=src, check=True, env={**env, "SIGNING_URL": signing_url})
    build = build_command(platform, artifact, dp)
    print("build command:", " ".join(build))
    if dry:
        print("dry run: stopping before the build; defines:", json.dumps(defines, ensure_ascii=False))
        return
    subprocess.run(["flutter", "pub", "get"], cwd=app, check=True)
    subprocess.run(build, cwd=app, check=True)
    if platform == "android" and artifact == "aab":
        shutil.copyfile(os.path.join(app, "build/app/outputs/bundle/release/app-release.aab"),
                        os.path.join(ROOT, "android-app.aab"))
        print("OK android-app.aab" + ("" if signing_url else " (unsigned: no signing_url given)"))
    elif platform == "android":
        shutil.copyfile(os.path.join(app, "build/app/outputs/flutter-apk/app-release.apk"), os.path.join(ROOT, "android-app.apk"))
        print("OK android-app.apk" + ("" if signing_url else " (debug signed: no signing_url given)"))
    else:
        runner = os.path.join(app, "build/ios/iphoneos/Runner.app")
        if not os.path.isdir(runner):
            sys.exit("Runner.app missing")
        out = os.path.join(ROOT, "ios-app-unsigned")
        shutil.make_archive(out, "zip", os.path.dirname(runner), "Runner.app")
        print("OK ios-app-unsigned.zip (unsigned)")


if __name__ == "__main__":
    main()
