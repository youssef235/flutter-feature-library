import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/ui/dash/apps_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

class _Stub extends FeatureModule {
  _Stub(this.id);
  @override
  final String id;
  @override
  String get title => id;
  @override
  Map<String, WidgetBuilder> get routes => const {};
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

Future<AuthFeature> _auth() async {
  final kv = InMemoryKeyValueStore();
  kv.write(
    AuthCubit.sessionKey,
    '{"userId":"user-1","email":"y@b.app","displayName":"ي","token":"a.b.c"}',
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return auth;
}

/// The filter chips, the header count and the table all read the same list.
/// A counter that disagrees with the rows under it is the one number a person
/// will notice, so it is pinned here rather than trusted.
void main() {
  testWidgets('every counter on the apps page counts the same list', (
    tester,
  ) async {
    MidnightThemeConfig.reset();
    MidnightThemeConfig.light = true;
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final api = MemoryAppsApi();
    for (var i = 0; i < 3; i++) {
      await api.create('user-1', name: 'تطبيق $i', settings: const {});
    }
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    final auth = await tester.runAsync(_auth);
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: DashAppsPage(
          features: <FeatureModule>[
            auth!,
            for (final id in componentInfo.keys)
              if (id != 'auth') _Stub(id),
          ],
          store: store,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }

    expect(store.apps, hasLength(3));
    // The header says "٣ تطبيقات", and both counters that are on say ٣ too.
    expect(find.text('٣ تطبيقات'), findsOneWidget);
    expect(find.text('٣'), findsNWidgets(3)); // الكل, مسودة, sidebar badge
    // Three rows, each with the "كمل" action a draft carries.
    expect(find.text('كمل'), findsNWidgets(3));
    store.dispose();
  });

  testWidgets('the header counts what the chips count, and a build dates the '
      'row', (tester) async {
    MidnightThemeConfig.reset();
    MidnightThemeConfig.light = true;
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final api = MemoryAppsApi();
    for (var i = 0; i < 2; i++) {
      await api.create('user-1', name: 'فاشل $i', settings: const {});
    }
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    final auth = await tester.runAsync(_auth);
    await store.load();
    final now = DateTime.now();
    for (final app in store.apps) {
      app.build = AppBuild(
        buildId: 'b-${app.id}',
        appId: app.id,
        status: BuildStatus.failure,
        createdAt: now.subtract(const Duration(minutes: 5)),
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: DashAppsPage(
          features: <FeatureModule>[
            auth!,
            for (final id in componentInfo.keys)
              if (id != 'auth') _Stub(id),
          ],
          store: store,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }

    // «واحد» was hardcoded: two failed builds read «واحد فشل بناؤه» beside a
    // chip that said ٢. The header now names the same number.
    expect(find.textContaining('٢ فشل بناؤهم'), findsOneWidget);
    // «آخر تحديث» is the newest event, the build's start, not the day the app
    // was created.
    expect(find.text('منذ ٥ دقائق'), findsNWidgets(2));
    store.dispose();
  });
}
