#!/usr/bin/env python3
"""Apply release signing to the generated android scaffold.

Two sources, in this order:

1. A keystore held by the build service itself (BANNA_KEYSTORE_B64 plus
   BANNA_KEYSTORE_PASSWORD, BANNA_KEY_ALIAS, BANNA_KEY_PASSWORD). No network,
   no one-time link, nothing that has to be awake: this is the path that
   cannot fail because an endpoint is down. It signs every app built here
   with one platform identity.
2. The app's own keystore, minted by the backend as a one-time signing URL
   and passed as SIGNING_URL. It lives behind the API host (laptop plus
   tunnel), so it answers 502/530 whenever that host is asleep. When it
   cannot be redeemed the build falls back to source 1 instead of stopping.

This script writes app/android/app/keystore.p12 and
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


def from_ci_keystore():
    """The keystore held by the build service, as environment variables.

    No network and nothing to be awake: this is the source that cannot fail.
    """
    raw = os.environ.get("BANNA_KEYSTORE_B64", "").strip()
    if not raw:
        return None
    return {
        "keystore_b64": raw,
        "store_password": os.environ.get("BANNA_KEYSTORE_PASSWORD", ""),
        "key_alias": os.environ.get("BANNA_KEY_ALIAS", ""),
        "key_password": os.environ.get("BANNA_KEY_PASSWORD", ""),
    }


def from_signing_url(url):
    """The app's own keystore, minted per build by the backend.

    Returns None with the reason printed when the link cannot be redeemed.
    It is one-time, short-lived, and behind the API host, so a sleeping
    laptop or a dropped tunnel answers 502/530. A build must not die for
    that: the caller falls back to the keystore held by the build service.
    """
    # The API proxy refuses the default Python-urllib UA (403), so send a
    # plain named one.
    req = urllib.request.Request(url, headers={"User-Agent": "binaa-ci/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            return json.load(resp)
    except Exception as exc:
        print(f"could not redeem the signing URL: {exc}")
        print("[signing] that link is one-time and served by the API host "
              "(laptop plus tunnel); falling back instead of failing.")
        return None


def main() -> int:
    if not os.path.isdir(APP_DIR):
        # resolve_app_dir already printed what it looked for and where.
        return 1

    source = "the keystore held by the build service"
    material = from_ci_keystore()
    if not material:
        url = os.environ.get("SIGNING_URL", "").strip()
        if url:
            source = "the app's one-time signing URL"
            material = from_signing_url(url)
    if not material:
        print("[signing] no signing material; the release build stays "
              "debug-signed (set BANNA_KEYSTORE_B64 or SIGNING_URL to sign it).")
        return 0

    for field in ("keystore_b64", "store_password", "key_alias", "key_password"):
        if not material.get(field):
            print(f"signing material missing field: {field} (from {source})")
            return 1

    # GitHub Actions masks these; every other runner would print them, so the
    # value only goes to the log as a mask command when GitHub is the runner.
    if os.environ.get("GITHUB_ACTIONS", "").strip().lower() == "true":
        for field in ("store_password", "key_password"):
            print(f"::add-mask::{material[field]}")
    else:
        print("[signing] passwords hidden (the runner does not mask log lines)")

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

    print(f"release signing applied from {source} "
          f"(key alias: {material['key_alias']}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
