import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  Future<(AppsStore, List<FeatureModule>)> setup(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final auth = AuthFeature()
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    await t.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    store.bindUser('user-1');
    return (store, <FeatureModule>[auth]);
  }

  testWidgets('store app shows إدارة المتجر and it opens the admin screen', (
    t,
  ) async {
    final (store, features) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجري',
        template: AppTemplate.store,
        components: const [],
      ),
    );
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.ensureVisible(find.byKey(const Key('open-store-admin')));
    await t.tap(find.byKey(const Key('open-store-admin')));
    await t.pumpAndSettle();
    expect(find.text('مفيش أقسام لسه. أضف أول قسم.'), findsOneWidget);
    store.dispose();
  });

  testWidgets('other templates have no إدارة المتجر button', (t) async {
    final (store, features) = await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'مطعمي',
        template: AppTemplate.restaurant,
        components: const [],
      ),
    );
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: app!.id),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('open-store-admin')), findsNothing);
    store.dispose();
  });
}
