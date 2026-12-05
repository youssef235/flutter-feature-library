// "الإشعارات المُرسلة" asks the store-admin route one page at a time: the
// server's total drives an "عرض المزيد" button, and pressing it appends the
// next page instead of reloading the list.
import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final api = MemoryAppsApi();

  List<SentNotification> many(int n) => [
    for (var i = 1; i <= n; i++)
      SentNotification(
        title: 'إشعار رقم $i',
        body: 'نص $i',
        createdAt: DateTime(2026, 12, 5, 1, 0),
      ),
  ];

  Future<AppsStore> setup(WidgetTester t) async {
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
    return store;
  }

  testWidgets('a full first page shows how many of the total and asks for '
      'more', (t) async {
    final store = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    api.sentItems = many(25);
    final bus = EventBus();
    final auth = AuthFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    final notifications = NotificationsFeature(
      repository: FakeNotificationsRepository(latency: Duration.zero),
    )..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));

    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(
          features: <FeatureModule>[auth, notifications],
          store: store,
          appId: app!.id,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('open-owner-inbox')));
    await t.tap(find.byKey(const Key('open-owner-inbox')));
    await t.pumpAndSettle();

    expect(api.lastSentPage, 0);
    expect(api.lastSentSize, 20);
    expect(find.text('عرض 20 من 25'), findsOneWidget);
    expect(find.byKey(const Key('sent.more')), findsOneWidget);

    await t.tap(find.byKey(const Key('sent.more')));
    await t.pumpAndSettle();

    expect(api.lastSentPage, 1);
    expect(find.byKey(const Key('sent.more')), findsNothing);
    expect(find.byKey(const Key('sent.count')), findsNothing);
    store.dispose();
  });

  testWidgets('a short first page asks for nothing more', (t) async {
    final store = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const ['notifications'],
      ),
    );
    api.sentItems = many(3);
    final bus = EventBus();
    final auth = AuthFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    final notifications = NotificationsFeature(
      repository: FakeNotificationsRepository(latency: Duration.zero),
    )..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));

    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(
          features: <FeatureModule>[auth, notifications],
          store: store,
          appId: app!.id,
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('open-owner-inbox')));
    await t.tap(find.byKey(const Key('open-owner-inbox')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('sent.list')), findsOneWidget);
    expect(find.byKey(const Key('sent.more')), findsNothing);
    expect(find.byKey(const Key('sent.count')), findsNothing);
    store.dispose();
  });
}
