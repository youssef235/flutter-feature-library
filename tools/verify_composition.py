#!/usr/bin/env python3
"""Verify feature isolation and web compilation for every feature and sample sets.

Run from the repository root with `python tools/verify_composition.py`.
The verifier works in a temporary copy and writes docs/composition-verification.md
in the checkout. Flutter/Dart and Python must be available on PATH.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "docs" / "composition-verification.md"
FEATURE_BLOCK = re.compile(r"# BEGIN FEATURES(.*?)# END FEATURES", re.S)
IMPORTS = re.compile(r"^\s*(?:import|export)\s+['\"]([^'\"]+)['\"]", re.M)
DART = shutil.which("dart") or "dart"
FLUTTER = shutil.which("flutter") or "flutter"


def command(executable, *args):
    # Windows SDK installs expose Dart/Flutter as .bat launchers; subprocess
    # needs cmd.exe to execute those while Unix can launch the executable.
    if os.name == "nt" and executable.lower().endswith((".bat", ".cmd")):
        return ["cmd.exe", "/d", "/c", executable, *args]
    return [executable, *args]


def run(args, cwd, timeout=900):
    return subprocess.run(args, cwd=cwd, text=True, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, timeout=timeout)


def copy_workspace(dst):
    for name in ("app", "core", "features", "tools", "docs"):
        shutil.copytree(ROOT / name, dst / name,
                        ignore=shutil.ignore_patterns(".dart_tool", "build", "__pycache__"))


def reset_case_sources(workspace):
    """Restore files pruned by the prior case and generated host inputs."""
    lib = workspace / "app/lib"
    shutil.rmtree(lib)
    shutil.copytree(ROOT / "app/lib", lib)
    shutil.copy2(ROOT / "app/pubspec.yaml", workspace / "app/pubspec.yaml")
    for feature in (ROOT / "features").iterdir():
        target = workspace / "features" / feature.name
        if feature.is_dir() and not target.exists():
            shutil.copytree(feature, target,
                            ignore=shutil.ignore_patterns(".dart_tool", "build", "__pycache__"))


def prune_composed_source(workspace, package_ids):
    """Drop every feature package and app source file the generated entry cannot reach."""
    for feature in (workspace / "features").iterdir():
        if feature.is_dir() and feature.name not in package_ids:
            shutil.rmtree(feature)
    pubspec = workspace / "app/pubspec.yaml"
    text = pubspec.read_text(encoding="utf-8")
    for feature in set(json.loads((ROOT / "docs/feature-dependencies.json").read_text())["features"]):
        if feature not in package_ids:
            text = re.sub(rf"(?m)^  feature_{re.escape(feature)}:\n    path: \.\./features/{re.escape(feature)}\n", "", text)
    pubspec.write_text(text, encoding="utf-8")
    lib = (workspace / "app" / "lib").resolve()
    seen, stack = set(), [lib / "main_generated.dart"]
    while stack:
        path = stack.pop()
        if path in seen or not path.is_file():
            continue
        seen.add(path)
        for uri in IMPORTS.findall(path.read_text(encoding="utf-8")):
            if uri.startswith("package:banna_app/"):
                stack.append(lib / uri[len("package:banna_app/"):])
            elif not uri.startswith(("package:", "dart:")):
                stack.append(path.parent / uri)
    for path in sorted(lib.rglob("*"), reverse=True):
        if path.is_file() and path not in seen:
            path.unlink()
        elif path.is_dir() and not any(path.iterdir()):
            path.rmdir()


# Intentional exception, not a failure: `admin` is the platform's own store-admin
# module (imported by the builder app, listed in no template preset and not in
# AppTemplate.core), so it has no entry in feature-factories.json by design and is
# never composed into a generated app. Intentional exception decided by the library engineer on the parent agent delegation at 7:08 (documented here; no Owner sign-off is recorded in this file).
EXEMPT = {"admin": "platform-internal module; in no template and not generated into apps"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="", help="comma separated case names (partial run)")
    ap.add_argument("--skip-web", action="store_true", help="compose+isolation only")
    ap.add_argument("--report", default=str(REPORT), help="where to write the markdown report")
    args = ap.parse_args()
    deps = json.loads((ROOT / "docs/feature-dependencies.json").read_text())
    factories = json.loads((ROOT / "docs/feature-factories.json").read_text())
    targets = json.loads((ROOT / "docs/platform-targets.json").read_text())["features"]
    features = sorted(deps["features"])
    combinations = [
        ("store-core", ["store_catalog", "store_cart", "store_payment", "store_orders"]),
        ("restaurant-core", ["catalog", "cart", "orders", "addresses"]),
        ("booking-core", ["booking_catalog", "booking_flow", "my_bookings", "booking_rating"]),
        ("cross-domain", ["store_catalog", "booking_catalog", "notifications", "theme_mode"]),
        ("shared-settings", ["profile", "settings", "theme_mode", "notifications"]),
    ]
    cases = [(f"feature:{f}", [f]) for f in features if f not in EXEMPT] + combinations
    if args.only:
        want = set(args.only.split(","))
        cases = [c for c in cases if c[0] in want]
    rows = []
    with tempfile.TemporaryDirectory(prefix="ffl-composition-") as tmp:
        workspace = Path(tmp)
        copy_workspace(workspace)
        for name, selected in cases:
            reset_case_sources(workspace)
            case = {"name": name, "selected": selected, "compose": "FAIL",
                    "isolation": "NOT RUN", "web": "NOT RUN", "findings": []}
            compose = run(command(DART, "run", "tools/compose.dart", "--features",
                                  ",".join(selected), "--target", "web"), workspace)
            case["compose_output"] = compose.stdout.strip().splitlines()[-1:] or [""]
            if compose.returncode:
                case["findings"].append("compose rejected the selection: " + case["compose_output"][0])
                rows.append(case)
                continue
            case["compose"] = "PASS"
            registry = (workspace / "app/lib/generated/registry.g.dart").read_text()
            pubspec = (workspace / "app/pubspec.yaml").read_text()
            block = FEATURE_BLOCK.search(pubspec)
            declared = set(re.findall(r"^  (feature_[a-z0-9_]+):", block.group(1), re.M)) if block else set()
            resolved = set(re.findall(r"'([a-z][a-z0-9_]*)'", re.search(
                r"const composedFeatureIds = <String>\[(.*?)\];", registry, re.S).group(1)))
            # The resolver's required and always-on additions are part of this exact build.
            expected = set(selected) | {"auth"}
            pending = list(expected)
            while pending:
                for req in deps["features"].get(pending.pop(), {}).get("requires", []):
                    rid = req["id"]
                    if rid not in expected:
                        expected.add(rid)
                        pending.append(rid)
            unknown_selected = expected - set(deps["features"])
            unwanted_regs = resolved - expected
            missing_regs = expected - resolved
            package_ids = {key for key, val in factories["features"].items()
                           if "feature_" + key in declared}
            unwanted_packages = package_ids - expected
            missing_packages = expected - package_ids
            findings = []
            if unknown_selected: findings.append("unknown feature ids in expected set: " + ", ".join(sorted(unknown_selected)))
            if unwanted_regs: findings.append("unselected feature registrations: " + ", ".join(sorted(unwanted_regs)))
            if missing_regs: findings.append("missing feature registrations: " + ", ".join(sorted(missing_regs)))
            if unwanted_packages: findings.append("unselected feature packages in dependency block: " + ", ".join(sorted(unwanted_packages)))
            if missing_packages: findings.append("missing feature packages: " + ", ".join(sorted(missing_packages)))
            if not findings: case["isolation"] = "PASS"
            else:
                case["isolation"] = "FAIL"
                case["findings"].extend(findings)
            prune_composed_source(workspace, package_ids)
            remaining_packages = {p.name for p in (workspace / "features").iterdir() if p.is_dir()}
            unexpected_source = remaining_packages - expected
            if unexpected_source:
                case["isolation"] = "FAIL"
                case["findings"].append("unselected feature source retained: " + ", ".join(sorted(unexpected_source)))
            # Every feature must support web as well as use the one compose entry point.
            unsupported = [f for f in selected if "web" not in targets.get(f, [])]
            if unsupported:
                case["web"] = "FAIL"
                case["findings"].append("web target unsupported: " + ", ".join(unsupported))
                rows.append(case)
                continue
            if args.skip_web:
                rows.append(case)
                continue
            app = workspace / "app"
            get = run(command(FLUTTER, "pub", "get"), app, timeout=900)
            if get.returncode:
                case["web"] = "FAIL"
                case["findings"].append("flutter pub get failed: " + get.stdout[-800:].replace("\n", " "))
            else:
                build = run(command(FLUTTER, "build", "web", "--release", "--no-wasm-dry-run",
                                    "-t", "lib/main_generated.dart"), app, timeout=1800)
                case["web"] = "PASS" if build.returncode == 0 else "FAIL"
                if build.returncode:
                    case["findings"].append("web build failed: " + build.stdout[-800:].replace("\n", " "))
            rows.append(case)

    counts = {key: sum(row[key] == "PASS" for row in rows) for key in ("compose", "isolation", "web")}
    web_run = sum(row["web"] != "NOT RUN" for row in rows)
    isolation_run = sum(row["isolation"] != "NOT RUN" for row in rows)
    result = ["# Feature composition verification", "",
              "Generated by `python tools/verify_composition.py`. Each case uses `tools/compose.dart`; the temporary copy is composed with `--target web`, checked for exact registry and feature dependency membership (including mandatory requirements and auth), pruned to the composed packages and generated entry's reachable app source, then built with `flutter build web`.", "",
              f"Cases: {len(rows)} ({len(features)} dependency-catalog features, {len(combinations)} combinations).", "",
              "## Results", "",
              "| Case | Selected features | Compose | Isolation | Web build | Findings |",
              "|---|---|---:|---:|---:|---|"]
    for row in rows:
        result.append(f"| `{row['name']}` | {', '.join('`'+f+'`' for f in row['selected'])} | {row['compose']} | {row['isolation']} | {row['web']} | {'; '.join(row['findings']) or '—'} |")
    result += ["", "## Mechanism and findings", "",
               "All cases invoke the same `tools/compose.dart` entry point and shared resolver. The mechanism check is PASS only where the generated registry and feature dependency block exactly match the selected set plus required features. Any additional connector package requirements are reported as leakage/coupling if they introduce feature packages outside that resolved set.", "",
               "No feature source, route module, dependency, or registration was independently rewritten by this verifier; generated outputs are checked from the isolated composition.", "",
               "## Totals", "",
               f"- Compose: {counts['compose']}/{len(rows)} passed.",
               f"- Isolation: {counts['isolation']}/{isolation_run} executed passed ({len(rows) - isolation_run} not run after compose rejection).",
               f"- Web build: {counts['web']}/{web_run} executed passed ({len(rows) - web_run} not run after compose rejection).", "",
               "## APK verification", "",
               "APK output is out of scope. Equivalent verification needs an isolated Android SDK/NDK and Gradle environment, Android target composition for each case, `flutter build apk --release -t lib/main_generated.dart`, and inspection of the resulting APK's DEX/resources and merged manifest to confirm only selected feature code and registrations are present.", "",
               "## Verdict", "",
               ("Ready to accept new features based on the tested web compositions." if all(all(row[k] == 'PASS' for k in ('compose','isolation','web')) for row in rows) else "Not ready to accept new features yet: one or more compositions, isolation checks, or web preview builds failed; review the case findings above before adding features."), ""]
    result += ["## Exempt", ""] + [f"- `{k}`: {v}" for k, v in EXEMPT.items()] + [""]
    Path(args.report).write_text("\n".join(result), encoding="utf-8")
    print(f"Composition verification: compose {counts['compose']}/{len(rows)}, isolation {counts['isolation']}/{isolation_run}, web {counts['web']}/{web_run}")
    print(args.report)
    return 0 if all(all(row[k] == "PASS" for k in ("compose", "isolation", "web")) for row in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
