#!/usr/bin/env python3
"""Tests for tools/keystore.py: a real keytool run, no password ever printed."""
import hashlib
import json
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOL = os.path.join(ROOT, "tools", "keystore.py")


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def run(args):
    p = subprocess.run([sys.executable, TOOL] + args, capture_output=True, text=True)
    return p.returncode, p.stdout, p.stderr


def main():
    with tempfile.TemporaryDirectory() as d:
        code, out, err = run(
            ["new", "--app-id", "app-1", "--app-name", "متجر ورد", "--out-dir", d]
        )
        assert code == 0, err
        info = json.loads(out)
        assert os.path.exists(info["keystore"]), info
        assert os.path.exists(info["backup"]), info
        assert info["sha256"] == sha(info["keystore"])

        password = open(info["password_file"], encoding="utf-8").read().strip()
        assert len(password) >= 16
        mode = os.stat(info["password_file"]).st_mode & 0o777
        assert mode == 0o600, oct(mode)

        # The password must never appear in what the tool prints.
        assert password not in out and password not in err

        # The keystore opens with the stored password.
        code, out2, err2 = run(
            ["check", "--keystore", info["keystore"], "--password-file", info["password_file"]]
        )
        assert code == 0, err2
        assert json.loads(out2)["ok"] is True
        assert password not in out2 and password not in err2

        # The encrypted backup opens with the same password and is the same key.
        plain = os.path.join(d, "restored.jks")
        p = subprocess.run(
            ["openssl", "enc", "-d", "-aes-256-cbc", "-pbkdf2", "-iter", "200000",
             "-in", info["backup"], "-out", plain, "-pass", "stdin"],
            input=(password + "\n").encode(),
            capture_output=True,
        )
        assert p.returncode == 0, p.stderr.decode()[:300]
        assert sha(plain) == info["sha256"]

        # A wrong password must not open the backup.
        p = subprocess.run(
            ["openssl", "enc", "-d", "-aes-256-cbc", "-pbkdf2", "-iter", "200000",
             "-in", info["backup"], "-out", os.path.join(d, "nope.jks"), "-pass", "stdin"],
            input=b"wrong-password-wrong-password\n",
            capture_output=True,
        )
        assert p.returncode != 0, "a wrong password opened the backup"

        # Generating over an existing key refuses instead of overwriting it.
        code, out3, err3 = run(
            ["new", "--app-id", "app-1", "--app-name", "متجر ورد", "--out-dir", d]
        )
        assert code != 0 and "already exists" in err3, err3

        # A caller-provided password file is used as is.
        pw2 = os.path.join(d, "given.password")
        with open(pw2, "w", encoding="utf-8") as f:
            f.write("a-given-password-1234\n")
        os.chmod(pw2, 0o600)
        code, out4, err4 = run(
            ["new", "--app-id", "app-2", "--app-name", "x", "--out-dir", d,
             "--password-file", pw2]
        )
        assert code == 0, err4
        assert "a-given-password-1234" not in out4 + err4

    print("keystore tests OK")


if __name__ == "__main__":
    main()
