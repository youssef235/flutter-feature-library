import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/dashboard_pages.dart';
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

/// One details page for a fresh restaurant app. [key] makes a second call build
/// a new state instead of reusing the first one's.
Future<(AppsStore, String, List<FeatureModule>)> _pumpDetails(
  WidgetTester tester, {
  Key? key,
  Size size = const Size(1440, 900),
}) async {
  MidnightThemeConfig.reset();
  MidnightThemeConfig.light = true;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final api = MemoryAppsApi();
  final created = await api.create(
    'user-1',
    name: 'مطعم',
    settings: {
      'template': 'restaurant',
      'features': ['auth', 'catalog'],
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
  testWidgets('the last builds block lists the newest three, one word each', (
    tester,
  ) async {
    // No history yet: the block says so instead of showing an empty list.
    final (store, id, features) = await _pumpDetails(tester);
    expect(find.text('آخر البيلدات'), findsOneWidget);
    expect(find.text('لا يوجد بناء بعد. أول بناء سيظهر هنا.'), findsOneWidget);

    final api = store.api!;
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => api.startBuild('user-1', id));
    }
    // A fresh page reads the history: the newest three, the fourth dropped.
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: DashAppDetailsPage(
          key: const ValueKey('again'),
          store: store,
          features: features,
          appId: id,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('بيلد ١'), findsOneWidget);
    expect(find.text('بيلد ٣'), findsOneWidget);
    expect(find.text('بيلد ٤'), findsNothing);
    // One state word per row, and no row without one.
    expect(find.text('جاري'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the dashboard pages block draws a row per page and hides one', (
    tester,
  ) async {
    const given = [
      DashboardPage(
        id: 'catalog.products',
        collection: 'products',
        label: 'المنتجات',
      ),
      DashboardPage(
        id: 'catalog.orders',
        collection: 'orders',
        label: 'الطلبات',
      ),
      DashboardPage(
        id: 'catalog.customers',
        collection: 'customers',
        label: 'العملاء',
      ),
    ];
    DashboardPages.loader = (features) async => given;
    addTearDown(() => DashboardPages.loader = null);

    final (store, id, _) = await _pumpDetails(tester);
    expect(find.text('صفحات لوحة التحكم'), findsOneWidget);
    // One row per page the app really has, each with its own eye and handle.
    expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(given.length));
    expect(find.byIcon(Icons.drag_indicator), findsNWidgets(given.length));
    for (final page in given) {
      expect(find.text(page.label), findsAtLeastNWidgets(1));
    }

    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump(const Duration(milliseconds: 200));

    // The eye wrote the page's id to the app's own dashboard settings.
    final saved = store.byId(id)!.settings['dashboard'] as Map;
    expect(saved['hidden'], contains(given.first.id));
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('both new blocks fit a 390 phone without overflowing', (
    tester,
  ) async {
    DashboardPages.loader = (features) async => const [
      DashboardPage(
        id: 'catalog.products',
        collection: 'products',
        label: 'المنتجات',
      ),
    ];
    addTearDown(() => DashboardPages.loader = null);
    await _pumpDetails(tester, size: const Size(390, 844));
    expect(find.text('صفحات لوحة التحكم'), findsOneWidget);
    expect(find.text('آخر البيلدات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a canceled retry keeps all three downloads on the successful build',
    (tester) async {
      final (store, id, features) = await _pumpDetails(tester);
      final api = store.api! as MemoryAppsApi;
      api.setBuildHistory(id, [
        AppBuild(
          buildId: 'canceled-retry',
          appId: id,
          status: BuildStatus.canceled,
        ),
        AppBuild(buildId: 'successful', appId: id, status: BuildStatus.success),
      ]);
      await store.loadBuilds(id);
      expect(store.byId(id)!.build?.buildId, 'canceled-retry');
      expect(store.byId(id)!.deliverable?.buildId, 'successful');
      await tester.pumpWidget(
        MaterialApp(
          theme: Midnight.theme(MidnightTint.platform),
          home: DashAppDetailsPage(
            key: const ValueKey('delivery'),
            store: store,
            features: features,
            appId: id,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      for (final format in ['apk', 'aab', 'source']) {
        final button = find.descendant(
          of: find.byKey(Key('delivery.$format')),
          matching: find.text('تحميل'),
        );
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
      }
      expect(api.downloadRequests, [
        ('successful', 'apk'),
        ('successful', 'aab'),
        ('successful', 'source'),
      ]);
      expect(api.artifacts, isEmpty);
      expect(find.text('اطلب نسخة'), findsNothing);
      expect(find.text('أُلغي البناء'), findsWidgets);
    },
  );
}
