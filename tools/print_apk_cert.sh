#!/usr/bin/env bash
# Print the certificate the built APK carries, next to the certificate the
# build's own keystore holds, so anyone reading the CI log can see which
# certificate is inside the APK without trusting a summary.
#
# Usage: tools/print_apk_cert.sh [path-to-apk]
# Needs the BANNA_KEYSTORE_B64 / BANNA_KEYSTORE_PASSWORD / BANNA_KEY_ALIAS
# variables the android workflows load from the banna_signing group. Without
# them the APK's own certificate is still printed.
set -euo pipefail

apk="${1:-android-app.apk}"
if [ ! -f "$apk" ]; then
  apk="$(find . -name 'android-app.apk' -print -quit)"
fi
if [ -z "${apk:-}" ] || [ ! -f "$apk" ]; then
  echo "[cert] no android-app.apk was published; nothing to check"
  exit 1
fi

echo "[cert] apk: $apk ($(wc -c <"$apk" | tr -d ' ') bytes)"

# apksigner reads every signature scheme the APK carries; keytool only reads
# the v1 (jar) signature, which a modern AGP build may not even write.
apksigner=""
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/share/android-sdk}}"
if [ -d "$sdk/build-tools" ]; then
  apksigner="$(ls -d "$sdk"/build-tools/*/apksigner 2>/dev/null | sort -V | tail -1)"
fi
if [ -z "$apksigner" ] && command -v apksigner >/dev/null 2>&1; then
  apksigner="$(command -v apksigner)"
fi

echo "[cert] certificate inside the apk:"
if [ -n "$apksigner" ]; then
  "$apksigner" verify --print-certs "$apk" | grep -E 'Signer #|Verified using|DN:|digest' || true
else
  keytool -printcert -jarfile "$apk" | sed -n '1,24p'
fi

if [ -n "${BANNA_KEYSTORE_B64:-}" ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  printf '%s' "$BANNA_KEYSTORE_B64" | base64 -d >"$tmp/held.p12"
  echo "[cert] certificate in the keystore this build held:"
  keytool -list -v -keystore "$tmp/held.p12" \
    -storepass "${BANNA_KEYSTORE_PASSWORD:?}" \
    -alias "${BANNA_KEY_ALIAS:-banna}" |
    grep -E '^[[:space:]]*(Alias name|Owner|Issuer|Valid from|SHA1|SHA256):' || true
else
  echo "[cert] this build held no keystore (BANNA_KEYSTORE_B64 is empty);"
  echo "[cert] the certificate above is the only evidence for this apk"
fi
