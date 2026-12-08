import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// The build screen shows the last line the build job wrote, so the wait has
/// something real in it. The line comes from the server on every poll; when
/// the server has none, the screen shows none.
void main() {
  Future<(AppsStore, MemoryAppsApi, String)> open({String? log}) async {
    final api = MemoryAppsApi();
    await api.create(
      'u-1',
      name: 'مطعم',
      settings: {
        'template': 'restaurant',
        'features': ['auth'],
      },
    );
    api.buildLogText = log;
    final store = AppsStore.memory(api: api)
      ..bindUser('u-1')
      ..pollEvery = const Duration(milliseconds: 20);
    await store.load();
    final app = store.apps.first;
    await store.startBuild(app.id);
    final buildId = store.byId(app.id)!.build!.buildId;
    api.script[buildId] = [BuildStatus.inProgress];
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return (store, api, buildId);
  }

  test('the newest log line of a running build reaches the screen', () async {
    final (store, _, buildId) = await open(
      log: 'Building with sound null safety\n\nRunning Gradle task'
          ' assembleRelease\n\n',
    );
    expect(store.logTailFor(buildId), 'Running Gradle task assembleRelease');
    store.dispose();
  });

  test('no log yet means no line, never an invented one', () async {
    final (store, _, buildId) = await open(log: null);
    expect(store.logTailFor(buildId), isNull);
    expect(store.logTailFor(null), isNull);
    store.dispose();
  });
}
