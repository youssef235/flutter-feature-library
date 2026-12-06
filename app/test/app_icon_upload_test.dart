import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// Uploading an icon and saving it on the app, or clearing it again.
void main() {
  test('the icon is uploaded and its URL is saved in the app settings', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('u-1');
    await pumpEventQueue();
    final app = await store.create(
      name: 'متجر',
      template: AppTemplate.all.first,
      components: const [],
    );

    final url = await store.uploadIcon([1, 2, 3], filename: 'logo.png');
    expect(url, 'https://cdn.example/icon.png');
    expect(api.uploads, ['logo.png:3']);

    await store.setIcon(app.id, url);
    expect(store.byId(app.id)!.iconUrl, 'https://cdn.example/icon.png');
    // The rest of the settings survive the write.
    expect(store.byId(app.id)!.settings['template'], isNotNull);

    await store.setIcon(app.id, null);
    expect(store.byId(app.id)!.iconUrl, isNull);
  });

  test('a failed upload is reported in plain words', () async {
    final api = MemoryAppsApi()..failNext['uploadImage'] = const ApiException('X');
    final store = AppsStore.memory(api: api);
    store.bindUser('u-1');
    await pumpEventQueue();
    await expectLater(
      store.uploadIcon([1]),
      throwsA(isA<AppsFailure>()),
    );
  });
}
