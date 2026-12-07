import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// The build poller asks the server only while a build is going **and** the tab
/// is on screen. Both reasons to stop are pinned here, because a dashboard left
/// open in a background tab all day must not keep hitting somebody's laptop.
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

  test('a visible tab keeps checking until the build finishes', () async {
    final (store, api) = await open();
    final app = store.apps.first;
    await store.startBuild(app.id);
    final buildId = store.byId(app.id)!.build!.buildId;
    api.script[buildId] = [BuildStatus.inProgress, BuildStatus.success];

    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(store.byId(app.id)!.build!.status, BuildStatus.success);
    store.dispose();
  });

  test('a hidden tab does not ask the server at all', () async {
    final (store, api) = await open();
    final app = store.apps.first;
    store.setVisible(false);
    await store.startBuild(app.id);
    final buildId = store.byId(app.id)!.build!.buildId;
    api.script[buildId] = [BuildStatus.inProgress, BuildStatus.success];

    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(store.byId(app.id)!.build!.status, BuildStatus.queued);

    // Coming back does one refresh and then carries on.
    store.setVisible(true);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(store.byId(app.id)!.build!.status, BuildStatus.success);
    store.dispose();
  });
}
