import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/home_screen.dart';
import 'package:banna_app/ui/dash/template_page.dart';
import 'package:banna_app/ui/platform_home_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The platform home page (after sign-in) shows the platform itself. It never
/// lists the client's apps; those stay on the "تطبيقاتي" page ('/apps').
void main() {
  late AppsStore store;
  late List<FeatureModule> features;

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store = AppsStore.memory(api: MemoryAppsApi());
    features = <FeatureModule>[
      AuthFeature()..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      ),
    ];
    final auth = features.whereType<AuthFeature>().first;
    await tester.pumpWidget(
      MaterialApp(
        routes: {'/apps': (_) => HomeScreen(features: features, store: store)},
        home: PlatformHomePage(features: features, store: store),
      ),
    );
    await tester.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() async {
      await store.create(
        name: 'متجر الورد السري',
        template: AppTemplate.store,
        components: AppTemplate.store.components,
      );
    });
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the home page says plainly that POS is not built yet', (
    tester,
  ) async {
    await pump(tester, const Size(1400, 1000));
    expect(find.byKey(const Key('home.coming-soon')), findsOneWidget);
    expect(find.text('قريب'), findsOneWidget);
    expect(
      find.textContaining('نقاط بيع'),
      findsOneWidget,
      reason: 'the POS system is named as coming, not as done',
    );
    expect(find.textContaining('لم يُبنَ بعد'), findsOneWidget);
  });

  testWidgets('wide: shows the platform sections and no client app', (
    tester,
  ) async {
    await pump(tester, const Size(1440, 900));
    expect(find.byKey(PlatformHomePage.heroKey), findsOneWidget);
    expect(find.text('ابنِ تطبيقك\nبمكوّنات جاهزة'), findsOneWidget);
    expect(find.text('تطبيقاتي'), findsOneWidget, reason: 'the nav tab');
    expect(find.text('قدرات '), findsNothing); // rich text, not a plain Text
    expect(
      find.textContaining('متجر الورد السري'),
      findsNothing,
      reason: 'the home page never lists the client apps',
    );
    expect(find.text('آخر النشاطات'), findsNothing);
    expect(tester.takeException(), isNull);
    store.dispose();
  });

  testWidgets('the تطبيقاتي tab opens the apps page with the app on it', (
    tester,
  ) async {
    await pump(tester, const Size(1440, 900));
    await tester.tap(find.byKey(PlatformHomePage.appsTabKey));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('متجر الورد السري'), findsWidgets);
    store.dispose();
  });

  testWidgets('new app button opens the one template picker', (tester) async {
    await pump(tester, const Size(1440, 900));
    await tester.tap(find.byKey(PlatformHomePage.newAppKey));
    await tester.pumpAndSettle();
    // One entry, one screen: the home button opens the same card picker the
    // apps page opens. The old wizard step 0 («الخطوة 1 من 5 · القالب») is not
    // reachable from here any more.
    expect(find.byType(DashTemplatePage), findsOneWidget);
    expect(find.text('الخطوة 1 من 5 · القالب'), findsNothing);
    store.dispose();
  });

  testWidgets('narrow screen: no overflow, still no client app', (
    tester,
  ) async {
    await pump(tester, const Size(390, 844));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -3000),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('متجر الورد السري'), findsNothing);
    store.dispose();
  });
}
