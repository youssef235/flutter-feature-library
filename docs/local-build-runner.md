# Local build runner (build the APK on the owner's own computer)

The platform site can ask a small program on the owner's Windows laptop to build the
APK. No paid service, no card, no CI minutes.

```
site (https, Chrome/Edge)  --fetch-->  runner on 127.0.0.1:8787  -->  tools/export_source.py
                                                                  -->  flutter build apk
site  <--download link (127.0.0.1:8787/apk/<job>)--  runner      (also copied to Desktop)
```

## What the owner does
1. Once: `git clone https://github.com/youssef235/flutter-feature-library.git C:\banna-runner`
   (private repo: Git for Windows opens a browser sign-in on first use; sign in as youssef235.
   Alternative: `banna-runner.zip` from `python3 tools/make_runner_bundle.py`.)
2. Once: `powershell -ExecutionPolicy Bypass -File .\tools\local_runner\setup.ps1` (checks Flutter, Java, Python 3,
   Git for Windows; makes the one snapshot commit the export needs; accepts Android licenses).
3. Each session: `powershell -ExecutionPolicy Bypass -File .\tools\local_runner\run.ps1`, keep the window open.
4. On the site, open the app and press "ابنِ على جهازي". Progress shows on the page; when done,
   "تحميل الـ APK من جهازك" saves the file.

## Safety
- Listens on 127.0.0.1 only. Browser calls are accepted only from the platform origin
  (`https://app-builder-demo.pages.dev`, plus any `--origin` given at start); others get 403.
- Every request field is validated (ids, template, features, colors, name length). Nothing from a
  request reaches a shell: the export tool gets an argument list, the build gets a JSON file.
- One build at a time (409 otherwise). No secrets stored or needed. The APK is debug-signed.

## Tests
- `python3 tools/local_runner/test_runner.py`: real HTTP, origin rules, validation, one real export,
  download (fake APK instead of Flutter).
- `app/test/local_build_panel_test.dart`: the site panel against a fake runner.
- Verified once on Linux: runner + real export + real `flutter build apk` (see PROGRESS).
- NOT verified: the .ps1 scripts (no PowerShell here), anything on Windows, Chrome's
  local-network permission prompt, a phone install.
