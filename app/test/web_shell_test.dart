import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The web shell's worker, pinned.
///
/// A browser could boot yesterday's index.html against today's hashed bundle,
/// and a white canvas with no error was the whole symptom. The fix is the
/// worker in `web/service_worker.js` plus the loader setting that stops Flutter
/// from registering its own. Neither is visible from Dart, so a future edit
/// could quietly bring the stale-bundle path back; these tests are what makes
/// that edit fail instead.
void main() {
  final index = File('web/index.html');
  final worker = File('web/service_worker.js');
  final headers = File('web/_headers');

  test('the shell registers our worker, not Flutter\'s', () {
    expect(index.existsSync(), isTrue);
    final html = index.readAsStringSync();
    // Flutter's generated worker caches the shell and answers navigations from
    // it: that is the stale bundle. It has to stay off.
    expect(html, contains('serviceWorkerVersion: null'));
    expect(html, contains("navigator.serviceWorker.register('/service_worker.js"));
    // The cache name is the build, so a deploy starts from an empty cache.
    expect(html, contains('window.__BUILD'));
    // And when the deployer wrote no stamp (21 Dec 2026: Cloudflare's own build
    // published an index.html without one), the version comes from the bundle's
    // ETag and the worker's ETag together.
    // The worker's own ETag has to be in the name: a deploy that changes only
    // the worker leaves the bundle's ETag identical, and a constant `?v=` would
    // keep the old worker installed for good (23 Dec 2026).
    // The version.txt branch is gone on purpose (30 Dec 2026, #584): production
    // answers /version.txt with 200 text/html and the whole shell, because the
    // SPA fallback swallows any missing path, so the HEAD+GET could never
    // return a stamp and only cost a round trip on every load. This assertion
    // is what keeps a silent request from coming back without its reason.
    expect(html, isNot(contains("fetch('/version.txt'")));
    expect(html, contains("headEtag('/flutter_bootstrap.js')"));
    expect(html, contains("headEtag('/service_worker.js')"));
    expect(html, contains("r.headers.get('etag')"));
    expect(html, contains("'/service_worker.js?v=' + encodeURIComponent(v)"));
  });

  test('a worker from an older build is removed, from the page and the worker',
      () {
    final html = index.readAsStringSync();
    final js = worker.readAsStringSync();
    // 23 Dec 2026: a profile that still carried Flutter's generated worker kept
    // it as a second registration, and it answered a navigation with the
    // previous build's index.html: a dead screen for a returning visitor.
    // Registering ours never replaced it, so both sides unregister anything that
    // is not this file.
    expect(js, contains('navigator.serviceWorker.getRegistrations()'));
    expect(js, contains('r.unregister()'));
    expect(html, contains('navigator.serviceWorker.getRegistrations()'));
    // Retry has to repair the state it was shown in. It used to be a bare
    // location.reload(), which walked straight back into the same dead screen.
    expect(html, contains('reg.unregister()'));
    expect(html, contains('caches.delete(k)'));
  });

  test('the worker takes over at once and asks the network for the shell', () {
    expect(worker.existsSync(), isTrue);
    final js = worker.readAsStringSync();
    expect(js, contains('self.skipWaiting()'));
    expect(js, contains('self.clients.claim()'));
    expect(js, contains("const CACHE = 'banna-' + VERSION;"));
    // The shell is network-first: a cached index.html must never win over a
    // reachable network.
    expect(js, contains("{ cache: 'no-store' }"));
    expect(js, contains("req.mode === 'navigate'"));
    // 21 Dec 2026: the cache-first branch answered with the previous build's
    // files and the app did not boot for a returning visitor. Every same-origin
    // GET is network-first now, and nothing may put `caches.match` in front of
    // `fetch` again.
    expect(
      js,
      isNot(contains('const networkFirst')),
      reason: 'a per-path cache-first branch is what served the stale bundle',
    );
    final fetchAt = js.indexOf('self.addEventListener(\'fetch\'');
    expect(fetchAt, greaterThan(0));
    final body = js.substring(fetchAt);
    expect(
      body.indexOf('await fetch('),
      lessThan(body.indexOf('caches.match(')),
      reason: 'the network must be asked before the cache is consulted',
    );
  });

  test('activate throws away every cache that is not this build', () {
    final js = worker.readAsStringSync();
    expect(js, contains("k.startsWith('banna-') && k !== CACHE"));
    expect(js, contains('caches.delete(k)'));
  });

  test('the boot line says what the wait is made of', () {
    final html = index.readAsStringSync();
    // 30 Dec 2026, store preview: the first frame landed at 17.9s, and the
    // timeline said why — main.dart.js 1.6 MB and canvaskit 1.5 MB arrived by
    // 10.2s, then seven font files were fetched one family after another from
    // 11.9s to 15.3s. The diag line counted only the engine, so it read
    // «engine 3 files» while the app sat in its own font loads. It counts both.
    expect(html, contains("' · fonts ' + fonts"));
    expect(html, contains("n.indexOf('.woff2')"));
    // And no timer puts the network verdict back: #578 removed it because 18s
    // is an ordinary cold start, not a bad connection.
    expect(
      html,
      isNot(contains("textContent = 'الشبكة بطيئة")),
      reason: 'the splash must not accuse the network; #578 settled that',
    );
  });

  test('the worker itself is never cached by the CDN', () {
    expect(headers.existsSync(), isTrue);
    final text = headers.readAsStringSync();
    expect(text, contains('/service_worker.js'));
    expect(
      RegExp(r'/service_worker\.js\n\s+Cache-Control: no-cache').hasMatch(text),
      isTrue,
    );
  });
}
