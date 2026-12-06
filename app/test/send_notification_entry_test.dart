// The dashboard's content admin sends a notification: the button appears
// for an app built with the notifications feature, and it writes one entry
// into the owner's inbox through the feature's own cubit.
import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  final api = MemoryAppsApi();

  Future<(AppsStore, List<FeatureModule>, NotificationsFeature)> setup(
    WidgetTester t,
  ) async {
    t.view.physicalSize = const Size(390, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = AppsStore.memory(api: api);
    final bus = EventBus();
    final auth = AuthFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    final notifications = NotificationsFeature(
      repository: FakeNotificationsRepository(latency: Duration.zero),
    )..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    await t.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    store.bindUser('user-1');
    return (store, <FeatureModule>[auth, notifications], notifications);
  }

  testWidgets('إرسال إشعار appears and stores the typed entry', (t) async {
    final (store, features, notifications) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));

    await t.ensureVisible(find.byKey(const Key('open-owner-inbox')));
    expect(find.byKey(const Key('open-owner-inbox')), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('send-notification')));
    await t.tap(find.byKey(const Key('send-notification')));
    await t.pumpAndSettle();
    expect(find.text('إرسال إشعار'), findsWidgets);

    api.notificationCount = 7;
    await t.enterText(find.byKey(const Key('broadcast.title')), 'عرض الليلة');
    await t.enterText(
      find.byKey(const Key('broadcast.body')),
      'خصم ٣٠٪ لحد ١٢ بالليل',
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('broadcast.submit')));
    await t.pumpAndSettle();

    expect(api.lastNotification, {
      'appId': app.id,
      'title': 'عرض الليلة',
      'body': 'خصم ٣٠٪ لحد ١٢ بالليل',
    });
    expect(find.text('اتبعت لـ 7 عميل.'), findsOneWidget);
    store.dispose();
  });

  testWidgets('a customer id sends to that customer only; an error shows', (
    t,
  ) async {
    final (store, features, _) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('send-notification')));
    await t.tap(find.byKey(const Key('send-notification')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('broadcast.title')), 'أهلاً');
    await t.enterText(find.byKey(const Key('broadcast.body')), 'نص');
    await t.enterText(find.byKey(const Key('broadcast.customer')), 'au_1');
    await t.pumpAndSettle();
    api.failNext['notify'] = const ApiException('السيرفر مشغول');
    await t.tap(find.byKey(const Key('broadcast.submit')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('broadcast.error')), findsOneWidget);
    await t.tap(find.byKey(const Key('broadcast.submit')));
    await t.pumpAndSettle();
    expect(api.lastNotification!['userId'], 'au_1');
    expect(find.text('اتبعت لـ 1 عميل.'), findsOneWidget);
    store.dispose();
  });

  testWidgets('without the notifications feature there is no send button', (
    t,
  ) async {
    final (store, features, _) = await setup(t);
    final withoutNotifications = features
        .where((f) => f.id != 'notifications')
        .toList();
    final app = await t.runAsync(
      () => store.create(
        name: 'تطبيق',
        template: AppTemplate.store,
        components: const [],
      ),
    );
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(
          features: withoutNotifications,
          store: store,
          appId: app!.id,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('send-notification')), findsNothing);
    store.dispose();
  });

  testWidgets('الإشعارات المُرسلة lists what this app sent', (t) async {
    final (store, features, _) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    api.sentItems = [
      SentNotification(
        title: 'عرض الليلة',
        body: 'خصم ٣٠٪ لحد ١٢ بالليل',
        createdAt: DateTime(2026, 12, 5, 1, 0),
      ),
    ];
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('open-owner-inbox')));
    await t.tap(find.byKey(const Key('open-owner-inbox')));
    await t.pumpAndSettle();

    expect(api.lastSentQuery, app.id);
    expect(find.byKey(const Key('sent.list')), findsOneWidget);
    expect(find.text('عرض الليلة'), findsOneWidget);
    expect(find.text('خصم ٣٠٪ لحد ١٢ بالليل'), findsOneWidget);
    store.dispose();
  });

  testWidgets('an empty list says nothing was sent yet', (t) async {
    final (store, features, _) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    api.sentItems = const [];
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('open-owner-inbox')));
    await t.tap(find.byKey(const Key('open-owner-inbox')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('sent.empty')), findsOneWidget);
    store.dispose();
  });

  testWidgets('a failing list shows the server message', (t) async {
    final (store, features, _) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    api.failNext['sent'] = const ApiException('السيرفر مشغول');
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('open-owner-inbox')));
    await t.tap(find.byKey(const Key('open-owner-inbox')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('sent.error')), findsOneWidget);
    store.dispose();
  });
}
