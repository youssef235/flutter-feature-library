// One source for the build state: the newest build the server knows, running
// or finished. Before this the page could say «جاهز · آخر بيلد ناجح» in the
// header while the build list right under it said «جاري» (24 Dec 2026), and it
// drew «مسودة / لا يوجد بناء بعد» for the moment before the first answer came.
import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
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

Future<(AppsStore, String, List<FeatureModule>)> _pump(
  WidgetTester tester, {
  Key? key,
}) async {
  MidnightThemeConfig.reset();
  MidnightThemeConfig.light = true;
  tester.view.physicalSize = const Size(1440, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final api = MemoryAppsApi();
  final created = await api.create(
    'user-1',
    name: 'متجر',
    settings: {
      'template': 'store',
      'features': ['auth', 'store_catalog'],
    },
  );
  final store = AppsStore.memory(api: api)..bindUser('user-1');
  final auth = await tester.runAsync(_auth);
  addTearDown(store.dispose);
  await store.load();
  final features = <FeatureModule>[
    auth!,
    for (final id in componentInfo.keys)
      if (id != 'auth') _Stub(id),
  ];
  await tester.pumpWidget(
    MaterialApp(
      theme: Midnight.theme(MidnightTint.platform),
      home: DashAppDetailsPage(
        key: key,
        store: store,
        features: features,
        appId: created.id,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  return (store, created.id, features);
}

void main() {
  testWidgets('a running build wins over the last successful one', (
    tester,
  ) async {
    final (store, id, _) = await _pump(tester);
    final api = store.api! as MemoryAppsApi;
    api.setBuildHistory(id, [
      AppBuild(buildId: 'running', appId: id, status: BuildStatus.inProgress),
      AppBuild(buildId: 'done', appId: id, status: BuildStatus.success),
    ]);

    await tester.runAsync(() => store.loadBuilds(id));
    await tester.pump(const Duration(milliseconds: 300));

    final app = store.byId(id)!;
    expect(app.build?.buildId, 'running', reason: 'the running build is now');
    expect(app.building, isTrue);
    expect(app.deliverable?.buildId, 'done', reason: 'the files stay the last success');
    expect(find.text('قيد البناء'), findsWidgets);
    expect(find.text('يوجد بناء جارٍ'), findsOneWidget);
    expect(find.text('إعادة البناء'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finished build hands the page back to the last success', (
    tester,
  ) async {
    final (store, id, _) = await _pump(tester);
    final api = store.api! as MemoryAppsApi;
    api.setBuildHistory(id, [
      AppBuild(buildId: 'done', appId: id, status: BuildStatus.success),
    ]);

    await tester.runAsync(() => store.loadBuilds(id));
    await tester.pump(const Duration(milliseconds: 300));

    expect(store.byId(id)!.building, isFalse);
    // Ready, and the build control is there and usable, by name.
    expect(find.text('إعادة البناء'), findsOneWidget);
    expect(find.text('يوجد بناء جارٍ'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
