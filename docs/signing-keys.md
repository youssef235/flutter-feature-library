# Signing keys per app

Every app gets its own Android signing key. The key is the client's: they
download it once and keep it, because a lost key means a lost update path on
Google Play. We keep an encrypted copy and nothing else.

## What exists (local, tested)

`tools/keystore.py`:

- `new --app-id <id> --app-name "<name>" --out-dir <dir>` generates a PKCS12
  keystore (RSA 2048, validity 10000 days, alias `banna`) with a random
  24-character password. The password is written to a mode-0600 file, never
  printed, and the tool's JSON output does not contain it.
- The same run writes `<id>.jks.enc`, an AES-256-CBC (PBKDF2, 200k
  iterations) backup locked with that password. That backup is what we keep.
- `check --keystore <file> --password-file <file>` proves the key opens,
  without echoing the password.

Tests: `python3 tools/test_keystore.py` (real keytool run; asserts the
password is absent from stdout/stderr, the backup restores to the same
sha256, a wrong password fails, and an existing key is never overwritten).

## Where the password lives

Only in the vault, as a login item named `Keystore <app name>`, saved with
`tools vault create --password-path <file>` (the vault reads the file and
deletes it). It is never in the repo, never in chat, and never in a build log.
The client's own download carries their password because the key is useless
without it; that copy belongs to them.

## Not built yet

- The platform button that generates a key per app and lets the client
  download it: needs the backend to store the encrypted backup and serve it
  once. Backend work waits for the owner's explicit go.
- Uploading the key to Codemagic (or to the CI) needs the owner's account.
- iOS signing needs an Apple Developer account, which the owner does not have
  yet: it stays blocked and costs nothing until then.
