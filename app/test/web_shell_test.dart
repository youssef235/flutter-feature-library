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
    // published an index.html without one), the bundle's ETag is the same
    // fingerprint: the version must still change per deploy.
    expect(html, contains("fetch('/main.dart.js', { method: 'HEAD' })"));
    expect(html, contains("r.headers.get('etag')"));
    expect(html, contains("'/service_worker.js?v=' + encodeURIComponent(v)"));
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
