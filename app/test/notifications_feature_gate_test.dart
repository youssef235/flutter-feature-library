// An app that never chose the notifications feature has no inbox: the server
// answers its store-admin notifications route with 403 FEATURE_NOT_ENABLED.
// The dashboard used to ask anyway, so every page that showed such an app
// fired a failing request. The store now answers from the app's own
// components and never sends the request.
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

void main() {
  test('an app without the feature sends no notifications request', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('user-1');
    final app = await store.create(
      name: 'من غير إشعارات',
      template: AppTemplate.store,
      components: const ['store_catalog'],
    );

    final page = await store.sentNotifications(app.id);

    expect(page.items, isEmpty);
    expect(page.total, 0);
    expect(api.lastSentQuery, isNull, reason: 'the request must not be sent');
  });

  test('an app with the feature reads its own inbox', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('user-1');
    final app = await store.create(
      name: 'بإشعارات',
      template: AppTemplate.store,
      components: const ['store_catalog', 'notifications'],
    );

    await store.sentNotifications(app.id);

    expect(api.lastSentQuery, app.id);
  });

  test('sending from an app without the feature is refused in Arabic', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('user-1');
    final app = await store.create(
      name: 'من غير إشعارات',
      template: AppTemplate.store,
      components: const ['store_catalog'],
    );

    await expectLater(
      store.sendNotification(app.id, title: 'x', body: 'y'),
      throwsA(
        isA<AppsFailure>().having(
          (e) => e.message,
          'message',
          contains('الإشعارات مش مفعّلة'),
        ),
      ),
    );
  });
}
