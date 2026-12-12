import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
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
    final kv = InMemoryKeyValueStore();
    kv.write(
      AuthCubit.sessionKey,
      '{"userId":"user-1","email":"y@b.app","displayName":"ي","token":"a.b.c"}',
    );
    final auth = AuthFeature()
      ..init(FeatureContext(eventBus: EventBus(), storage: kv));
    await t.runAsync(auth.cubit.restoreSaved);
    store.bindUser('user-1');
    return (store, <FeatureModule>[auth]);
  }

  for (final template in [AppTemplate.store, AppTemplate.restaurant]) {
    testWidgets(
      '${template.id} details opens the same dashboard from both entry points',
      (t) async {
        final (store, features) = await setup(t);
        addTearDown(store.dispose);
        final app = (await t.runAsync(
          () => store.create(
            name: 'تطبيق الاختبار',
            template: template,
            components: const [],
          ),
        ))!;
        for (final fromBuild in [true, false]) {
          String? opened;
          await t.pumpWidget(
            MaterialApp(
              key: ValueKey(fromBuild),
              onGenerateRoute: (settings) {
                opened = settings.name;
                return MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(body: Text('dashboard destination')),
                );
              },
              home: fromBuild
                  ? AppDetailsPage(
                      features: features,
                      store: store,
                      appId: app.id,
                    )
                  : DashAppDetailsPage(
                      features: features,
                      store: store,
                      appId: app.id,
                    ),
            ),
          );
          await t.pump(const Duration(milliseconds: 300));
          final button = fromBuild
              ? find.byKey(const Key('open-app-dashboard'))
              : find.byKey(const Key('dash_open_dashboard'));
          expect(button, findsOneWidget, reason: "fromBuild=$fromBuild");
          await t.ensureVisible(button);
          await t.tap(button);
          await t.pumpAndSettle();
          final route = StoreRoute.parse(opened);
          expect(route?.appId, app.id);
          expect(route?.kind, StorePageKind.overview);
          expect(find.text('dashboard destination'), findsOneWidget);
        }
      },
    );
  }
}
