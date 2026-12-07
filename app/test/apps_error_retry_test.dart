import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

void main() {
  // The apps page shows its error block when store.loadError is set. The
  // service worker has no fetch handler and writes no cache entries, and the
  // API answers no-store, so a failed call cannot be replayed from a cache.
  // What the retry must do is ask the server again.
  test('the retry after a failed load asks the server again', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api)
      ..pollEvery = const Duration(milliseconds: 5);
    store.bindUser('u1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final before = api.listCalls;
    expect(before, greaterThan(0));

    api.failNext['list'] = const ApiException('boom', statusCode: 500);
    await store.reload();
    expect(store.loadError, isNotNull, reason: 'the failure is shown');
    expect(api.listCalls, before + 1, reason: 'the retry is a new request');

    await store.reload();
    expect(store.loadError, isNull, reason: 'the next answer clears it');
    expect(api.listCalls, before + 2);
    store.dispose();
  });

  test('a retry pressed during a load still reaches the server', () async {
    final api = MemoryAppsApi();
    final gate = Completer<void>();
    api.hold = gate;
    final store = AppsStore.memory(api: api)
      ..pollEvery = const Duration(milliseconds: 5);
    store.bindUser('u2');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(api.listCalls, 1, reason: 'the first request is in flight');

    final retry = store.reload();
    api.hold = null;
    gate.complete();
    await retry;
    expect(api.listCalls, greaterThan(1),
        reason: 'a retry never returns without a new request');
    store.dispose();
  });
}
