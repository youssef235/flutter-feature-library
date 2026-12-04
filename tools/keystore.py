#!/usr/bin/env python3
"""Signing keystore for one app: generate, encrypt a backup, keep the password out.

The password is never printed and never written next to the key on our side:
it goes to a private file (mode 0600) for the vault, and the encrypted backup
is locked with that same password.

    python3 tools/keystore.py new --app-id <id> --app-name "<name>" --out-dir /path
    python3 tools/keystore.py new ... --password-file /path/pw   # reuse a stored one

Output is JSON without the password:

    {"app_id", "alias", "keystore", "backup", "password_file", "sha256", "dname"}
"""
import argparse
import hashlib
import json
import os
import secrets
import stat
import subprocess
import sys

KEYTOOL = os.environ.get("KEYTOOL", "keytool")
OPENSSL = os.environ.get("OPENSSL", "openssl")


def _run(cmd, stdin_bytes=None):
    p = subprocess.run(cmd, input=stdin_bytes, capture_output=True)
    if p.returncode != 0:
        # Never echo a command line that carries a password.
        raise SystemExit(
            "command failed: %s\n%s"
            % (os.path.basename(cmd[0]), p.stderr.decode("utf-8", "replace")[:800])
        )
    return p


def _write_private(path, text):
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)


def _sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def new(args):
    app_id = args.app_id.strip()
    if not app_id or any(c in app_id for c in " \t/\\'\"$`;"):
        raise SystemExit("bad app id")
    name = (args.app_name or app_id).strip()
    if len(name) > 60 or any(ord(c) < 32 for c in name):
        raise SystemExit("bad app name")
    os.makedirs(args.out_dir, exist_ok=True)
    alias = args.alias
    keystore = os.path.join(args.out_dir, "%s.jks" % app_id)
    backup = os.path.join(args.out_dir, "%s.jks.enc" % app_id)
    password_file = args.password_file or os.path.join(
        args.out_dir, "%s.password" % app_id
    )

    if os.path.exists(keystore):
        raise SystemExit("keystore already exists: %s" % keystore)

    made_here = not args.password_file
    if made_here:
        _write_private(password_file, secrets.token_urlsafe(24))
    password = open(password_file, encoding="utf-8").read().strip()
    if len(password) < 16:
        raise SystemExit("password too short (16+ characters)")

    dname = "CN=%s, O=Banna, C=EG" % name.replace(",", " ")
    _genkeypair(keystore, alias, dname, args.validity_days, password)

    # An encrypted backup we keep, locked with the same password.
    _run(
        [
            OPENSSL,
            "enc",
            "-aes-256-cbc",
            "-pbkdf2",
            "-iter",
            "200000",
            "-salt",
            "-in",
            keystore,
            "-out",
            backup,
            "-pass",
            "stdin",
        ],
        stdin_bytes=(password + "\n").encode(),
    )

    os.chmod(password_file, stat.S_IRUSR | stat.S_IWUSR)
    print(
        json.dumps(
            {
                "app_id": app_id,
                "alias": alias,
                "keystore": keystore,
                "backup": backup,
                "password_file": password_file,
                "sha256": _sha256(keystore),
                "dname": dname,
            },
            ensure_ascii=False,
        )
    )


def _genkeypair(keystore, alias, dname, days, password):
    env = dict(os.environ, KEYSTORE_PASSWORD=password)
    p = subprocess.run(
        [
            KEYTOOL,
            "-genkeypair",
            "-keystore",
            keystore,
            "-storetype",
            "PKCS12",
            "-alias",
            alias,
            "-keyalg",
            "RSA",
            "-keysize",
            "2048",
            "-validity",
            str(days),
            "-dname",
            dname,
            "-storepass:env",
            "KEYSTORE_PASSWORD",
            "-keypass:env",
            "KEYSTORE_PASSWORD",
        ],
        capture_output=True,
        env=env,
    )
    if p.returncode != 0:
        raise SystemExit("keytool failed: " + p.stderr.decode("utf-8", "replace")[:800])
    return p


def check(args):
    """Proves a keystore opens with the stored password, without echoing it."""
    password = open(args.password_file, encoding="utf-8").read().strip()
    env = dict(os.environ, KEYSTORE_PASSWORD=password)
    p = subprocess.run(
        [
            KEYTOOL,
            "-list",
            "-keystore",
            args.keystore,
            "-storepass:env",
            "KEYSTORE_PASSWORD",
        ],
        capture_output=True,
        env=env,
    )
    if p.returncode != 0:
        raise SystemExit("keystore does not open: " + p.stderr.decode("utf-8", "replace")[:400])
    text = p.stdout.decode("utf-8", "replace")
    print(json.dumps({"ok": True, "entries": text.count("PrivateKeyEntry")}))


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    n = sub.add_parser("new")
    n.add_argument("--app-id", required=True)
    n.add_argument("--app-name", default="")
    n.add_argument("--out-dir", required=True)
    n.add_argument("--alias", default="banna")
    n.add_argument("--validity-days", type=int, default=10000)
    n.add_argument("--password-file", default="")
    c = sub.add_parser("check")
    c.add_argument("--keystore", required=True)
    c.add_argument("--password-file", required=True)
    args = ap.parse_args()
    if args.cmd == "new":
        new(args)
    else:
        check(args)


if __name__ == "__main__":
    main()
