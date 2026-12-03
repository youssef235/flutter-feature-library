#!/usr/bin/env python3
"""Builds banna-runner.zip: the committed tree plus setup.ps1 / run.ps1 at the top.

  python3 tools/make_runner_bundle.py [--out banna-runner.zip]

The user unzips it once, runs setup.ps1, then run.ps1. Contains no secrets (the committed
tree only; no .git, no keys). Same commit gives the same zip."""
import argparse, io, os, subprocess, sys, tarfile, zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FIXED = (2026, 1, 1, 0, 0, 0)
README = """Banna local build runner
========================
1) Unzip this folder anywhere (a short path such as C:\\banna-runner is best).
2) Open PowerShell in the folder and run, once:
     powershell -ExecutionPolicy Bypass -File .\\setup.ps1
3) Every time you want to build from the site:
     powershell -ExecutionPolicy Bypass -File .\\run.ps1
   Keep that window open. Then open the platform site in Chrome or Edge, open your app,
   and press "build on my computer". The APK is also copied to your Desktop.
Needs: Flutter + Android SDK, Java JDK 17, Python 3, Git for Windows. setup.ps1 tells you
what is missing. The runner listens on this computer only (127.0.0.1:8787).
"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="banna-runner.zip")
    a = ap.parse_args()
    tar = subprocess.run(["git", "archive", "HEAD"], cwd=ROOT, capture_output=True, check=True).stdout
    entries = {}
    with tarfile.open(fileobj=io.BytesIO(tar)) as t:
        for m in t.getmembers():
            if m.isfile():
                entries["banna-runner/" + m.name] = (t.extractfile(m).read(), m.mode & 0o111 != 0)
    for name in ("setup.ps1", "run.ps1"):
        entries["banna-runner/" + name] = (open(os.path.join(ROOT, "tools", "local_runner", name), "rb").read(), False)
    entries["banna-runner/README-RUNNER.txt"] = (README.encode("utf-8"), False)
    with zipfile.ZipFile(a.out, "w", zipfile.ZIP_DEFLATED) as z:
        for name in sorted(entries):
            data, exe = entries[name]
            zi = zipfile.ZipInfo(name, FIXED)
            zi.external_attr = (0o755 if exe else 0o644) << 16
            zi.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(zi, data)
    print("%s: %d files, %.1f MB" % (a.out, len(entries), os.path.getsize(a.out) / 1e6))


if __name__ == "__main__":
    main()
