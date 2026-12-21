import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:banna_app/home_screen.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
import 'package:banna_app/ui/dash/apps_page.dart';
import 'package:banna_app/ui/dash/template_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// Records the name each pushed route carries, so a test can prove the address
/// the owner is looking at survives the push.
class _RouteNames extends NavigatorObserver {
  final List<String?> pushed = [];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route.settings.name);
  }
}

void main() {
  testWidgets('dashboard buttons work: wizard creates an app', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = <FeatureModule>[
      AuthFeature()..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      ),
    ];
    final routeNames = _RouteNames();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [routeNames],
        home: HomeScreen(features: features, store: store),
      ),
    );
    final auth = features.whereType<AuthFeature>().first;
    await tester.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.apps, isEmpty, reason: 'a new account starts empty');

    await tester.tap(find.text('تطبيق جديد'));
    await tester.pumpAndSettle();
    // One entry, one screen: the same card picker the apps page opens. The old
    // wizard step 0 («الخطوة ١ من ٥ · القالب») is no longer reachable.
    expect(find.byType(DashTemplatePage), findsOneWidget);
    expect(find.text('الخطوة ١ من ٥ · القالب'), findsNothing);
    // The picker offers the three cards the preset data names; the blank
    // template is not one of them any more.
    await tester.tap(find.textContaining('متجر').first);
    await tester.pump();
    await tester.tap(find.text('التالي — المميزات'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('التالي').last);
    await tester.pumpAndSettle();
    // Colors, then the name, then the review.
    await tester.tap(find.textContaining('التالي').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('wizard.name.field')),
      'تطبيقي الجديد',
    );
    await tester.pump();
    await tester.tap(find.textContaining('التالي').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء التطبيق'));
    await tester.pumpAndSettle();
    expect(store.apps.length, 1);

    // «فتح» on the row: the app's page opens, and the route it is pushed under
    // is the app's own address. An unnamed push drops the fragment from the
    // browser's URL (`?d1=1#/apps` became `?d1=1`), and reloading that address
    // showed the platform's 404 page.
    // The wizard sits over the list; come back to the first route so the row
    // is on screen.
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((r) => r.isFirst);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DashAppRow));
    await tester.pumpAndSettle();
    expect(find.byType(DashAppDetailsPage), findsOneWidget);
    expect(routeNames.pushed.last, '/apps/${store.apps.first.id}');
    expect(find.text('تطبيقي الجديد'), findsWidgets);
    expect(find.text('مسودة — لم يبدأ البناء'), findsOneWidget);
    expect(find.byKey(const Key('start_build')), findsOneWidget);
    expect(find.byKey(const Key('download_apk')), findsNothing);

    // The back-and-help tail is covered by its own tests: the created app now
    // sits behind the template and features screens, so one «رجوع» no longer
    // lands on the dashboard.
    store.dispose();
  });

  test('component picker is scoped to the template', () {
    expect(AppTemplate.restaurant.allows('cart'), isTrue);
    expect(AppTemplate.restaurant.allows('store_cart'), isFalse);
    expect(AppTemplate.restaurant.allows('booking_flow'), isFalse);
    expect(AppTemplate.store.allows('store_orders'), isTrue);
    expect(AppTemplate.store.allows('orders'), isFalse);
    expect(AppTemplate.bookings.allows('my_bookings'), isTrue);
    expect(AppTemplate.bookings.allows('catalog'), isFalse);
    for (final t in AppTemplate.all) {
      expect(t.allows('auth'), isTrue);
    }
  });

  test('each user sees only their own apps', () async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('user-a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await store.create(
      name: 'تطبيق أ',
      template: AppTemplate.store,
      components: AppTemplate.store.components,
    );
    expect(store.apps.length, 1);
    store.bindUser('user-b');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(store.apps, isEmpty);
    store.dispose();
  });

  test('two creates in the same millisecond get different ids', () async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('user-a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final ids = <String>{};
    for (var i = 0; i < 5; i++) {
      final a = await store.create(
        name: 'تطبيق',
        template: AppTemplate.store,
        components: AppTemplate.store.components,
      );
      ids.add(a.id);
    }
    expect(ids.length, 5);
    final first = ids.first;
    await store.remove(first);
    expect(store.apps.length, 4, reason: 'delete removes exactly one app');
    store.dispose();
  });
}
