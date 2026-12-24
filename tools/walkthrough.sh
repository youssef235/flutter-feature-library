#!/usr/bin/env bash
# Walks a built APK on the connected emulator, one instruction per line.
# Used by .github/workflows/walkthrough-apk.yml. It only taps, types, swipes
# and screenshots; it never changes the app or the backend.
#
#   walkthrough.sh steps.txt [screenshot-dir]
set -uo pipefail
steps="${1:?usage: walkthrough.sh steps.txt [shot-dir]}"
shotdir="${2:-walkthrough}"
mkdir -p "$shotdir"

adb wait-for-device
for _ in $(seq 1 90); do
  booted="$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
  [ "$booted" = "1" ] && break
  sleep 2
done
echo "device booted: $(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"

# Read every step first: adb reads stdin, and a plain `while read` loop would
# hand it the rest of the script (the install step swallowed the steps after it).
mapfile -t steps_lines < "$steps"
for line in "${steps_lines[@]}"; do
  case "$line" in ""|\#*) continue ;; esac
  # shellcheck disable=SC2086
  set -- $line
  case "$1" in
    wait)  sleep "${2:-2}" ;;
    tap)   adb shell input tap "$2" "$3" ;;
    swipe) adb shell input swipe "$2" "$3" "$4" "$5" 300 ;;
    type)  adb shell input text "$2" ;;
    back)  adb shell input keyevent 4 ;;
    install) echo "installing $2"; adb install -r "$2" 2>&1 | tail -5
             adb shell pm list packages | grep -i "$3" || echo "not installed: $3" ;;
    launch) adb shell monkey -p "$2" -c android.intent.category.LAUNCHER 1 2>&1 | tail -3 ;;
    shell) shift; adb shell "$@" 2>&1 | tail -30 ;;
    start) adb shell am start -W -n "$2" 2>&1 | tail -5 ;;
    logcat) adb logcat -d -t "${2:-400}" 2>/dev/null | grep -iE 'flutter|AndroidRuntime|FATAL|ActivityManager.*(Start|crash)' | tail -60 || true ;;
    dump)  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
           adb shell cat /sdcard/ui.xml || true ;;
    shot)  adb exec-out screencap -p > "$shotdir/$2.png"; echo "shot $2" ;;
    *)     echo "unknown step: $line" ;;
  esac
done

ls -l "$shotdir"
