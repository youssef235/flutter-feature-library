# What is live on www.benaa.site

The site does not carry a commit stamp of its own: the Cloudflare Pages build
runs `flutter build web` directly, so there is no `version.txt` and no
`window.__BUILD` on the live bundle. Until the deploy path is routed through
`tools/build_web.sh` (which stamps both), this file is the answer to "which
commit is live": one row per deploy, written by the `record-live-web` workflow
after the Cloudflare Pages check for a push to `main` finishes.

| Recorded (UTC) | Commit Pages built | Pages result | Live `main.dart.js` md5 |
| --- | --- | --- | --- |
