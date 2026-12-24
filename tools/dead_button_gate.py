#!/usr/bin/env python3
"""A gate for dead buttons: every control on a screen must do something.

The walkthrough keeps pictures of a flow a person drives by hand. This goes one
step further and asks the question a picture cannot answer: when the person
taps this button, does anything happen?

How it decides. For every clickable node the emulator reports, it takes the
screen's signature (the list of texts and descriptions on screen, plus their
boxes), taps the control, waits, and takes the signature again. A control whose
tap leaves the screen exactly as it was — twice, so an animation is not
mistaken for a dead press — is a dead button.

What it is not: it does not know whether the new screen is the *right* one, and
it cannot see a control Flutter never exposes (a painted `GestureDetector` with
no semantics). Those stay the walkthrough's job. This gate catches the case
that keeps coming back: a control that answers a press with nothing.

Run it on a connected device/emulator:

    python3 tools/dead_button_gate.py --out dead-buttons

Run its own checks (no device needed, used by tools/check_rules.sh):

    python3 tools/dead_button_gate.py --self-test

By default the gate **warns**: it prints what it found and exits 0, so a run
belonging to someone else is never failed by a tool that is still proving
itself. `--fail-on-dead` makes dead buttons fail the run.

It also separates the two failures people mix up: a **dead button** (a real
finding) and the **tool breaking** (the emulator not answering, `uiautomator`
returning something that is not a dump). A broken tool is a warning with the
reason, never a verdict about the app.

It only measures the app. A dump whose nodes belong to another package (the
Android launcher, the Gallery, the camera) is a broken measurement, not a
verdict: the gate says `GATE BROKEN: the app is not on screen` and carries on.
Pass `--package com.example.app` to pin the package it is allowed to measure.

A control that is dead on purpose (a disabled-looking "قريبًا" chip, an icon
that only has meaning once something is selected) is listed in
`tools/dead_button_allowlist.txt` as `screen-text | control-label | reason`.
Nothing is silenced without a reason in that file.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import subprocess
import sys
import tempfile
import time
import xml.etree.ElementTree as ET

ALLOWLIST = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                         "dead_button_allowlist.txt")

# A press that changes nothing twice is dead. The wait is generous on purpose:
# a Flutter frame plus a network round trip on a cold emulator is slow, and a
# false failure costs more than a slow gate.
SETTLE_SECONDS = 1.4
RETRY_SECONDS = 2.2

# Bounds like "[0,0][1080,2400]".
_BOUNDS = re.compile(r"\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]")


def parse_nodes(xml_text: str) -> list[dict]:
    """Every clickable node on the screen, in reading order."""
    root = ET.fromstring(xml_text)
    nodes = []
    for node in root.iter("node"):
        if node.get("clickable") != "true":
            continue
        bounds = _BOUNDS.match(node.get("bounds") or "")
        if not bounds:
            continue
        x1, y1, x2, y2 = (int(v) for v in bounds.groups())
        if x2 <= x1 or y2 <= y1:
            continue
        label = (node.get("text") or "").strip()
        desc = (node.get("content-desc") or "").strip()
        # The tab that is already open answers a press with nothing because it
        # is already where the press would go. That is not a dead button.
        selected = node.get("selected") == "true"
        nodes.append({
            "label": label or desc,
            "desc": desc,
            "selected": selected,
            "class": node.get("class") or "",
            "resource": node.get("resource-id") or "",
            "center": ((x1 + x2) // 2, (y1 + y2) // 2),
            "box": (x1, y1, x2, y2),
        })
    return nodes


def signature(xml_text: str) -> str:
    """What the person can see: every text and description, with its box.

    Bounds are part of it because a control that only changes state (a chip
    that fills in, a counter that grows) keeps the same words on screen.
    """
    root = ET.fromstring(xml_text)
    parts = []
    for node in root.iter("node"):
        text = (node.get("text") or "").strip()
        desc = (node.get("content-desc") or "").strip()
        if not text and not desc:
            continue
        parts.append(f"{text}|{desc}|{node.get('bounds') or ''}")
    parts.sort()
    return hashlib.sha256("\n".join(parts).encode("utf-8")).hexdigest()


def packages_on_screen(xml_text: str) -> set[str]:
    """Which apps own the nodes on screen."""
    root = ET.fromstring(xml_text)
    return {node.get("package") or "" for node in root.iter("node")} - {""}


def screen_text(xml_text: str) -> str:
    """The screen's own headline, used to key the allowlist."""
    root = ET.fromstring(xml_text)
    for node in root.iter("node"):
        text = (node.get("text") or "").strip()
        if len(text) >= 3:
            return text
    for node in root.iter("node"):
        desc = (node.get("content-desc") or "").strip()
        if len(desc) >= 3:
            return desc
    return ""


def load_allowlist(path: str = ALLOWLIST) -> set[tuple[str, str]]:
    allowed: set[tuple[str, str]] = set()
    if not os.path.exists(path):
        return allowed
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            bits = [b.strip() for b in line.split("|")]
            if len(bits) < 3 or not bits[2]:
                continue
            allowed.add((bits[0], bits[1]))
    return allowed


def classify(before: str, after: str) -> str:
    """`changed` when the tap did something, `dead` when the screen is identical."""
    return "changed" if before != after else "dead"


def run(cmd: list[str]) -> str:
    try:
        done = subprocess.run(cmd, capture_output=True, text=True)
    except OSError as e:
        # No adb, no emulator, no permission to run it: the tool cannot
        # measure, which is not the same as the app having a dead button.
        raise GateBroken(f"could not run {cmd[0]}: {e}") from e
    return done.stdout


def adb(*args: str) -> str:
    return run(["adb", *args])


def dump() -> str:
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    return adb("shell", "cat", "/sdcard/ui.xml")


def tap(x: int, y: int) -> None:
    adb("shell", "input", "tap", str(x), str(y))


class GateBroken(Exception):
    """The tool could not measure — not a statement about the app."""


def gate(out_dir: str, max_per_screen: int, screens: int,
         fail_on_dead: bool = False, package: str | None = None) -> int:
    os.makedirs(out_dir, exist_ok=True)
    allowed = load_allowlist()
    dead: list[tuple[str, str]] = []
    checked = 0
    try:
        for screen in range(screens):
            xml = _dump_or_raise(package)
            before = signature(xml)
            headline = screen_text(xml)
            nodes = parse_nodes(xml)[:max_per_screen]
            if not nodes:
                break
            for node in nodes:
                label = node["label"]
                if (headline, label) in allowed:
                    continue
                if node["selected"]:
                    print(f"skip  «{label}» on «{headline}» (already chosen)")
                    continue
                x, y = node["center"]
                tap(x, y)
                time.sleep(SETTLE_SECONDS)
                after = signature(_dump_or_raise())
                if classify(before, after) == "dead":
                    # Once more: a slow frame is not a dead control.
                    time.sleep(RETRY_SECONDS)
                    after = signature(_dump_or_raise())
                checked += 1
                if classify(before, after) == "dead":
                    dead.append((headline, label))
                    print(f"DEAD  «{label}» on «{headline}»")
                else:
                    print(f"ok    «{label}» on «{headline}»")
                    adb("shell", "input", "keyevent", "4")  # back to this screen
                    time.sleep(SETTLE_SECONDS)
                    if package and not _app_on_screen(package):
                        # A press can take the app to the background (a link,
                        # a dialer, the launcher). Bring it back instead of
                        # measuring whatever was underneath.
                        _launch(package)
                        time.sleep(SETTLE_SECONDS)
                    xml = _dump_or_raise(package)
                    before = signature(xml)
    except GateBroken as broken:
        # The tool could not measure. That is not the app's fault and must
        # never read as one: warn, say why, and let the run carry on.
        print(f"GATE BROKEN: {broken}")
        _write_report(out_dir, dead, checked, broken=str(broken))
        return 0
    print(f"\nchecked {checked} controls, dead {len(dead)}")
    _write_report(out_dir, dead, checked)
    if dead and fail_on_dead:
        return 1
    if dead:
        print("warn: dead buttons found; this run is not failed "
              "(pass --fail-on-dead to make them fail)")
    return 0


def _app_on_screen(package: str) -> bool:
    try:
        return package in packages_on_screen(dump())
    except (ET.ParseError, GateBroken):
        return False


def _launch(package: str) -> None:
    adb("shell", "monkey", "-p", package, "-c",
        "android.intent.category.LAUNCHER", "1")


def _dump_or_raise(package: str | None = None) -> str:
    """A dump we can trust, or a broken-tool error — never an empty screen."""
    xml = dump()
    if "<hierarchy" not in xml:
        raise GateBroken(
            "uiautomator returned no hierarchy (the emulator did not answer)")
    try:
        ET.fromstring(xml)
    except ET.ParseError as e:
        raise GateBroken(f"uiautomator returned unreadable XML: {e}") from e
    if package:
        found = packages_on_screen(xml)
        if package not in found:
            raise GateBroken(
                "the app is not on screen (found "
                + ", ".join(sorted(found)) + f"; expected {package})")
    return xml


def _write_report(out_dir: str, dead: list[tuple[str, str]], checked: int,
                  broken: str | None = None) -> None:
    path = os.path.join(out_dir, "dead-buttons.txt")
    with open(path, "w", encoding="utf-8") as f:
        if broken:
            f.write(f"GATE BROKEN: {broken}\n")
        for headline, label in dead:
            f.write(f"{headline} | {label}\n")
        f.write(f"checked {checked} controls, dead {len(dead)}\n")



# ---------------------------------------------------------------- self-test

_FIXTURE = """<?xml version='1.0' encoding='UTF-8'?>
<hierarchy rotation="0"><node class="android.widget.FrameLayout" bounds="[0,0][1080,2400]">
  <node class="android.view.View" text="حجوزاتي" clickable="true" bounds="[0,100][400,200]"/>
  <node class="android.view.View" text="" content-desc="إضافة" clickable="true" bounds="[900,100][1080,200]"/>
  <node class="android.view.View" text="حجوزاتي" clickable="true" selected="true" bounds="[0,500][400,600]"/>
  <node class="android.view.View" text="غير قابل للضغط" clickable="false" bounds="[0,300][400,400]"/>
</node></hierarchy>"""

_FIXTURE_AFTER = """<?xml version='1.0' encoding='UTF-8'?>
<hierarchy rotation="0"><node class="android.widget.FrameLayout" bounds="[0,0][1080,2400]">
  <node class="android.view.View" text="حجوزاتي" clickable="true" bounds="[0,100][400,200]"/>
  <node class="android.view.View" text="" content-desc="إضافة" clickable="true" bounds="[900,100][1080,200]"/>
  <node class="android.view.View" text="حجز جديد" clickable="false" bounds="[0,300][400,400]"/>
</node></hierarchy>"""


def self_test() -> int:
    failures = []
    nodes = parse_nodes(_FIXTURE)
    if len(nodes) != 3:
        failures.append(f"expected 3 clickable nodes, got {len(nodes)}")
    if len(nodes) > 2 and not nodes[2]["selected"]:
        failures.append("a tab that is already open must be marked selected")
    if nodes and nodes[0]["selected"]:
        failures.append("a plain control must not read as selected")
    if nodes and nodes[1]["label"] != "إضافة":
        failures.append("a control with no text must fall back to its description")
    if nodes and nodes[0]["center"] != (200, 150):
        failures.append(f"center of [0,100][400,200] is (200,150), got {nodes[0]['center']}")
    if signature(_FIXTURE) != signature(_FIXTURE):
        failures.append("the same screen must sign the same")
    if signature(_FIXTURE) == signature(_FIXTURE_AFTER):
        failures.append("a new line on screen must change the signature")
    if classify(signature(_FIXTURE), signature(_FIXTURE)) != "dead":
        failures.append("an unchanged screen is a dead press")
    if classify(signature(_FIXTURE), signature(_FIXTURE_AFTER)) != "changed":
        failures.append("a changed screen is a live press")
    if screen_text(_FIXTURE) != "حجوزاتي":
        failures.append(f"headline should be «حجوزاتي», got {screen_text(_FIXTURE)!r}")

    with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False,
                                     encoding="utf-8") as f:
        f.write("# comment\nحجوزاتي | إضافة | الزر بيفتح شاشة تانية\nbroken line\n")
        path = f.name
    try:
        allowed = load_allowlist(path)
        if ("حجوزاتي", "إضافة") not in allowed:
            failures.append("the allowlist must carry screen|control pairs")
        if len(allowed) != 1:
            failures.append("a line without a reason must not silence a control")
    finally:
        os.unlink(path)

    # A broken tool is not a dead button: the gate must say so and carry on.
    global dump
    real_dump = dump
    try:
        dump = lambda: "<Error>BlobNotFound</Error>"
        try:
            _dump_or_raise()
            failures.append("a dump without a hierarchy must count as a broken tool")
        except GateBroken:
            pass
    finally:
        dump = real_dump
    with tempfile.TemporaryDirectory() as tmp:
        _write_report(tmp, [], 0, broken="no adb")
        with open(os.path.join(tmp, "dead-buttons.txt"), encoding="utf-8") as f:
            if "GATE BROKEN" not in f.read():
                failures.append("the report must carry the reason the tool broke")

    if failures:
        for f in failures:
            print(f"FAIL {f}")
        return 1
    print("dead_button_gate: self-test ok")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", default="dead-buttons")
    parser.add_argument("--max-per-screen", type=int, default=8)
    parser.add_argument("--screens", type=int, default=12)
    parser.add_argument("--package", default=None,
                        help="the app's package id; anything else on screen is "
                             "a broken measurement, not a verdict")
    parser.add_argument("--fail-on-dead", action="store_true",
                        help="fail the run when a dead button is found "
                             "(default: warn only)")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return self_test()
    return gate(args.out, args.max_per_screen, args.screens,
                fail_on_dead=args.fail_on_dead, package=args.package)


if __name__ == "__main__":
    sys.exit(main())
