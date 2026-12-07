import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/ui/dash/home_page.dart';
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
    '{"userId":"user-1","email":"y@b.app","displayName":"يوسف","token":"a.b.c"}',
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return auth;
}

Future<(AppsStore, MemoryAppsApi)> _pump(WidgetTester tester) async {
  MidnightThemeConfig.reset();
  MidnightThemeConfig.light = true;
  tester.view.physicalSize = const Size(1440, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = MemoryAppsApi();
  final store = AppsStore.memory(api: api)..bindUser('user-1');
  final auth = (await tester.runAsync(_auth))!;
  addTearDown(store.dispose);
  await tester.runAsync(() => store.load());
  await tester.pumpWidget(
    MaterialApp(
      theme: Midnight.theme(MidnightTint.platform),
      home: DashHomePage(
        features: <FeatureModule>[
          auth,
          for (final id in componentInfo.keys)
            if (id != 'auth') _Stub(id),
        ],
        store: store,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  return (store, api);
}

void main() {
  testWidgets('an owner with no app is told to start from a template', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('ابنِ تطبيقك'), findsOneWidget);
    expect(find.text('لسه مفيش تطبيق — ابدأ من قالب'), findsOneWidget);
    expect(find.text('تطبيق جديد'), findsOneWidget);
    // The sidebar carries the same label, so the hero's own button is checked
    // by its text appearing at least once.
    expect(find.text('تطبيقاتي'), findsAtLeastNWidgets(1));
    // The platform's own numbers, from the catalog: four templates, every
    // feature the picker offers, and the three ready-made kinds.
    expect(find.text('٤'), findsOneWidget);
    expect(find.text('قوالب'), findsOneWidget);
    expect(find.text('٢٩'), findsOneWidget);
    expect(find.text('فيتشر'), findsOneWidget);
    expect(find.text('٣'), findsAtLeastNWidgets(1));
    expect(find.text('أنواع تطبيقات'), findsOneWidget);
    expect(componentInfo.length, 29);
    // The three steps, with the numbers they actually count.
    expect(find.text('اختار القالب'), findsOneWidget);
    expect(find.text('اختار الفيتشرز'), findsOneWidget);
    expect(find.text('ابني ونزّل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the status line counts the owner apps, one line, no names', (
    tester,
  ) async {
    final (store, api) = await _pump(tester);
    final app = await tester.runAsync(
      () => api.create(
        'user-1',
        name: 'مطعم النيل',
        settings: {
          'template': 'restaurant',
          'features': ['auth', 'catalog'],
        },
      ),
    );
    await tester.runAsync(() => store.load());
    final project = store.byId(app!.id)!;
    project.build = AppBuild(
      buildId: 'b-1',
      appId: project.id,
      status: BuildStatus.inProgress,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('عندك تطبيق واحد · واحد قيد البناء'), findsOneWidget);
    // The status line stays one line with no names; the newest apps block under
    // the steps is where a name appears, in the same row «تطبيقاتي» draws.
    expect(find.text('آخر التطبيقات'), findsOneWidget);
    expect(find.text('كل التطبيقات'), findsOneWidget);
    expect(find.text('مطعم النيل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
