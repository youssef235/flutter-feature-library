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
  });

  test('the worker takes over at once and asks the network for the shell', () {
    expect(worker.existsSync(), isTrue);
    final js = worker.readAsStringSync();
    expect(js, contains('self.skipWaiting()'));
    expect(js, contains('self.clients.claim()'));
    expect(js, contains("const CACHE = 'banna-' + VERSION;"));
    // The shell is network-first: a cached index.html must never win over a
    // reachable network.
    expect(js, contains("fetch(req, { cache: 'no-store' })"));
    expect(js, contains("req.mode === 'navigate'"));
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
