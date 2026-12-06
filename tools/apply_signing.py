#!/usr/bin/env python3
"""Apply per-app release signing to the generated android scaffold.

The backend mints a one-time signing URL per build and passes it as the
signing_url workflow input. Redeeming it once returns the app's keystore
and passwords as JSON. This script writes app/android/app/keystore.p12 and
app/android/app/key.properties, then rewrites the generated
build.gradle.kts so the release build type signs with them.

Secret values are never printed; they are registered as GitHub Actions
masks so no later log line can leak them either. The gradle patch refuses
to run when the exact debug-signing anchor is missing: template drift must
stop the build, not silently ship a debug-signed release.
"""
import json
import os
import sys
import urllib.request

# The GitHub workflow runs this after gen_app.sh in a full checkout, where the
# app sits under app/. The Codemagic path builds an exported project whose root
# IS the app, so the android dir is directly under it. Both layouts are real;
# guessing wrong used to fail the build with a bare FileNotFoundError.
CANDIDATE_DIRS = (os.path.join("app", "android", "app"),
                  os.path.join("android", "app"))


def resolve_app_dir():
    for candidate in CANDIDATE_DIRS:
        if os.path.isdir(candidate):
            return candidate
    print("signing scaffold not found. Looked for:")
    for candidate in CANDIDATE_DIRS:
        print("  " + os.path.abspath(candidate))
    print("Working directory: " + os.getcwd())
    print("Entries here: " + ", ".join(sorted(os.listdir("."))[:20]))
    return None


APP_DIR = resolve_app_dir() or CANDIDATE_DIRS[0]
GRADLE = os.path.join(APP_DIR, "build.gradle.kts")
KEYSTORE = os.path.join(APP_DIR, "keystore.p12")
KEY_PROPS = os.path.join(APP_DIR, "key.properties")

DEBUG_BLOCK = """    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }"""

RELEASE_BLOCK = """    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = file(keystoreProperties.getProperty("storeFile"))
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }"""

IMPORTS = "import java.util.Properties\nimport java.io.FileInputStream\n\n"

# In Gradle Kotlin DSL `java` resolves to the java extension, not the
# package, so the loader must use the imported simple names.
PROPS_LOADER = """val keystoreProperties = Properties().apply {
    load(FileInputStream(file("key.properties")))
}

"""


def main() -> int:
    if not os.path.isdir(APP_DIR):
        # resolve_app_dir already printed what it looked for and where.
        return 1

    url = os.environ.get("SIGNING_URL", "").strip()
    if not url:
        print("SIGNING_URL is empty; nothing to do (run with debug signing).")
        return 0

    # The API proxy refuses the default Python-urllib UA (403), so send a
    # plain named one.
    req = urllib.request.Request(url, headers={"User-Agent": "binaa-ci/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            material = json.load(resp)
    except Exception as exc:
        print(f"could not redeem the signing URL: {exc}")
        print("The URL is one-time and short-lived; a failed redeem means "
              "this build stops unsigned rather than falling back to the "
              "debug key. Re-run the build to mint a fresh URL.")
        return 1

    for field in ("keystore_b64", "store_password", "key_alias", "key_password"):
        if not material.get(field):
            print(f"signing material missing field: {field}")
            return 1

    # Mask every secret before any file write, so nothing can leak later.
    for field in ("store_password", "key_password"):
        print(f"::add-mask::{material[field]}")

    import base64
    with open(KEYSTORE, "wb") as fh:
        fh.write(base64.b64decode(material["keystore_b64"]))
    with open(KEY_PROPS, "w", encoding="utf-8") as fh:
        fh.write("storeFile=keystore.p12\n")
        fh.write(f"storePassword={material['store_password']}\n")
        fh.write(f"keyAlias={material['key_alias']}\n")
        fh.write(f"keyPassword={material['key_password']}\n")

    gradle = open(GRADLE, encoding="utf-8").read()
    if gradle.count(DEBUG_BLOCK) != 1 or gradle.count("android {") != 1:
        print("gradle anchor not found or ambiguous; refusing to patch "
              "(template drift). The build stops here instead of shipping "
              "a debug-signed release.")
        return 1
    gradle = IMPORTS + gradle
    gradle = gradle.replace("android {", PROPS_LOADER + "android {", 1)
    gradle = gradle.replace(DEBUG_BLOCK, RELEASE_BLOCK, 1)
    with open(GRADLE, "w", encoding="utf-8") as fh:
        fh.write(gradle)

    print(f"per-app signing applied (key alias: {material['key_alias']}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
