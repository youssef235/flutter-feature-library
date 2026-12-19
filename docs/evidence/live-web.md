# What is live on www.benaa.site

The site does not carry a commit stamp of its own: the Cloudflare Pages build
runs `flutter build web` directly, so there is no `version.txt` and no
`window.__BUILD` on the live bundle. Until the deploy path is routed through
`tools/build_web.sh` (which stamps both), the answer to "which commit is live"
is written by the `record-live-web` workflow after the Cloudflare Pages check
for a push to `main` finishes: it reads the commit Pages itself names, hashes
the live `main.dart.js`, and records both as a **commit status named
`live-web`** on that commit, plus one line in that run's summary.

`main` takes changes only through a pull request, so the record is not a row
committed to this file; the commit carries it. The same table, for the last
recorded deploy:

| Recorded (UTC) | Commit Pages built | Pages result | Live `main.dart.js` md5 |
| --- | --- | --- | --- |
