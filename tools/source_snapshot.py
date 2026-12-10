#!/usr/bin/env python3
"""The source-export baseline: three demo apps, hashed file by file.

The web work must not change what a generated app exports. This exports the
same three apps the baseline pinned (store, restaurant, bookings) through
tools/export_source.py and compares every file against
tools/baseline/source_snapshot.json.

  tools/source_snapshot.py --write    # pin the current tree as the baseline
  tools/source_snapshot.py            # check the tree against the baseline

The export is built from the committed tree (git archive HEAD), so the check
refuses to run on uncommitted changes under the exported paths: otherwise it
would quietly compare an old commit and call it green. Commit first, then run
the gate.

The library commit is stamped into README-EXPORT.md and build-metadata.json,
so those two files are compared with the commit and the fingerprints it feeds
blanked out: the point is that the code did not change, not that the hash of
the commit that shipped it did.
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SNAPSHOT = os.path.join(ROOT, "tools/baseline/source_snapshot.json")

# The three demo apps. Feature lists are the presets' own (app/lib/presets).
APPS = [
    {
        "id": "store",
        "template": "store",
        "app_name": "Baseline Store",
        "features": "auth,store_catalog,store_cart,store_payment,store_orders,"
        "store_favorites,store_coupons,store_support,addresses,notifications,"
        "profile,settings",
    },
    {
        "id": "restaurant",
        "template": "restaurant",
        "app_name": "Baseline Restaurant",
        "features": "auth,catalog,cart,orders,favorites,rating,addresses,"
        "coupons,loyalty,support",
    },
    {
        "id": "bookings",
        "template": "bookings",
        "app_name": "Baseline Bookings",
        "features": "auth,booking_catalog,booking_flow,my_bookings,"
        "booking_reminders,booking_rating,booking_search,booking_branches,"
        "booking_chat",
    },
]


def _normalized(name, data):
    """The bytes that must stay the same: everything except the commit stamp."""
    if name.endswith("build-metadata.json"):
        meta = json.loads(data)
        # All three are derived from the commit: the point is the code, not the
        # hash of the commit that shipped it.
        for key in ("library_sha", "source_sha256", "input_sha256"):
            meta.pop(key, None)
        return json.dumps(meta, sort_keys=True, ensure_ascii=False).encode()
    if name.endswith("README-EXPORT.md"):
        text = data.decode()
        text = re.sub(r"Library commit: [0-9a-f]+", "Library commit: <commit>", text)
        text = re.sub(r"\b[0-9a-f]{40,64}\b", "<sha>", text)
        return text.encode()
    return data


def export(app, out):
    cmd = [
        sys.executable,
        os.path.join(ROOT, "tools/export_source.py"),
        "--template",
        app["template"],
        "--app-id",
        "baseline-" + app["id"],
        "--app-name",
        app["app_name"],
        "--features",
        app["features"],
        "--out",
        out,
    ]
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit("FAIL export %s:\n%s%s" % (app["id"], r.stdout, r.stderr))
    return r.stdout.strip().splitlines()[-1]


def files_of(zip_path):
    import hashlib

    z = zipfile.ZipFile(zip_path)
    names = z.namelist()
    roots = {n.split("/", 1)[0] for n in names}
    prefix = roots.pop() + "/" if len(roots) == 1 else ""
    out = {}
    for name in sorted(names):
        rel = name[len(prefix):]
        if not rel or name.endswith("/"):
            continue
        out[rel] = hashlib.sha256(_normalized(rel, z.read(name))).hexdigest()
    return out


EXPORTED_PATHS = ("app", "core", "features")


def dirty_paths():
    r = subprocess.run(
        # app/test is not exported (the export drops tests), so it may be dirty.
        ["git", "status", "--porcelain", "--"]
        + list(EXPORTED_PATHS)
        + [":(exclude)app/test"],
        cwd=ROOT, capture_output=True, text=True,
    )
    if r.returncode != 0:
        return []
    # Build output (Gradle's .kotlin/, build/) is untracked and not exported:
    # only a source file or a pubspec can change what the export produces.
    out = []
    for line in r.stdout.splitlines():
        if not line.strip():
            continue
        path = line[3:].strip()
        if line.startswith("??") and not (
            path.endswith(".dart") or path.endswith("pubspec.yaml")
        ):
            continue
        out.append(line)
    return out


def measure():
    result = {}
    with tempfile.TemporaryDirectory() as tmp:
        for app in APPS:
            zip_path = os.path.join(tmp, app["id"] + ".zip")
            line = export(app, zip_path)
            result[app["id"]] = {
                "template": app["template"],
                "features": app["features"],
                "files": files_of(zip_path),
                "export_line": line,
            }
    return result


def main(argv):
    write = "--write" in argv
    measured = measure()
    if write:
        os.makedirs(os.path.dirname(SNAPSHOT), exist_ok=True)
        payload = {"apps": measured}
        with open(SNAPSHOT, "w") as f:
            json.dump(payload, f, indent=1, sort_keys=True)
            f.write("\n")
        total = sum(len(a["files"]) for a in measured.values())
        print(
            "baseline written: %s (%d files in %d apps)"
            % (os.path.relpath(SNAPSHOT, ROOT), total, len(measured))
        )
        for app_id, app in measured.items():
            print("  %-11s %d files" % (app_id, len(app["files"])))
        return 0

    dirty = dirty_paths()
    if dirty:
        print("FAIL source snapshot: uncommitted changes under %s" % ", ".join(EXPORTED_PATHS))
        for line in dirty[:20]:
            print("  " + line)
        print("  the export reads git archive HEAD: commit, then run the gate")
        return 1

    if not os.path.exists(SNAPSHOT):
        sys.exit("FAIL no baseline at %s: run --write once" % SNAPSHOT)
    with open(SNAPSHOT) as f:
        baseline = json.load(f)["apps"]

    bad = 0
    total = 0
    for app_id, app in measured.items():
        want = baseline.get(app_id)
        if want is None:
            print("FAIL %s: not in the baseline" % app_id)
            bad += 1
            continue
        now, then = app["files"], want["files"]
        total += len(now)
        added = sorted(set(now) - set(then))
        removed = sorted(set(then) - set(now))
        changed = sorted(p for p in set(now) & set(then) if now[p] != then[p])
        if added or removed or changed:
            bad += 1
            print("FAIL %s: %d added, %d removed, %d changed"
                  % (app_id, len(added), len(removed), len(changed)))
            for label, items in (("added", added), ("removed", removed), ("changed", changed)):
                for path in items[:20]:
                    print("  %s %s" % (label, path))
                if len(items) > 20:
                    print("  ... %d more %s" % (len(items) - 20, label))
        else:
            print("PASS %s: %d files match the baseline" % (app_id, len(now)))
    if bad:
        print("FAIL source snapshot: %d of %d apps differ from the baseline" % (bad, len(measured)))
        return 1
    print("PASS source snapshot: %d files in %d apps match the baseline" % (total, len(measured)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
