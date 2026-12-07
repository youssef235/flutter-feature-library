import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:banna_app/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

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
    await tester.pumpWidget(
      MaterialApp(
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
    // The wizard opens on the template step; the bar names it in the
    // dashboard's own digits («١ من ٥»), not the old frame's Latin ones.
    expect(find.text('الخطوة ١ من ٥ · القالب'), findsOneWidget);
    await tester.tap(find.text('تطبيق فارغ'));
    await tester.pump();
    // Components, then colors, then the name, then the review.
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('wizard.name.field')),
      'تطبيقي الجديد',
    );
    await tester.pump();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنشاء التطبيق'));
    await tester.pumpAndSettle();
    expect(store.apps.length, 1);
    expect(find.text('تطبيقي الجديد'), findsWidgets);
    expect(find.text('مسودة — لم يبدأ البناء'), findsOneWidget);
    expect(find.byKey(const Key('start_build')), findsOneWidget);
    expect(find.byKey(const Key('download_apk')), findsNothing);

    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();
    // The dashboard counts in Latin digits (1), never Arabic-Indic (١).
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.text('المساعدة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إزاي أبدأ تطبيق جديد؟'));
    await tester.pump();
    expect(find.textContaining('اختار قالب'), findsOneWidget);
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
