import 'dart:async';

import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// A build the page cannot read is not a build that is still going: after a few
/// failed polls the screen has to stop counting and say it cannot read the
/// state. And the log tail must never hold the status back.
void main() {
  Future<(AppsStore, MemoryAppsApi)> open() async {
    final api = MemoryAppsApi();
    await api.create(
      'u-1',
      name: 'مطعم',
      settings: {
        'template': 'restaurant',
        'features': ['auth'],
      },
    );
    final store = AppsStore.memory(api: api)
      ..bindUser('u-1')
      ..pollEvery = const Duration(milliseconds: 20);
    await store.load();
    return (store, api);
  }

  test('failed status reads stop reading as a running build', () async {
    final (store, api) = await open();
    final app = store.apps.first;
    await store.startBuild(app.id);
    final buildId = store.byId(app.id)!.build!.buildId;
    api.script[buildId] = List.filled(10, BuildStatus.inProgress);
    api.failBuildPolls = 5;

    await Future<void>.delayed(const Duration(milliseconds: 250));

    expect(store.buildStatusStale(app.id), isTrue);
    store.dispose();
  });

  test('a log that never answers does not hold the status back', () async {
    final (store, api) = await open();
    final app = store.apps.first;
    await store.startBuild(app.id);
    final buildId = store.byId(app.id)!.build!.buildId;
    api.script[buildId] = [BuildStatus.inProgress, BuildStatus.failure];
    api.buildLogText = 'line';
    final gate = Completer<void>();
    api.holdLog = gate;

    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(store.byId(app.id)!.build!.status, BuildStatus.failure);
    gate.complete();
    store.dispose();
  });
}
