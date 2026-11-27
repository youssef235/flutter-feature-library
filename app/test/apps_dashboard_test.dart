import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:banna_app/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard buttons work: wizard creates an app', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory();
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
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.apps, isEmpty, reason: 'a new account starts empty');

    await tester.tap(find.text('+ تطبيق جديد'));
    await tester.pumpAndSettle();
    expect(find.text('الخطوة ١ من ٤ · القالب'), findsOneWidget);
    await tester.tap(find.text('تطبيق فارغ'));
    await tester.pump();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'تطبيقي الجديد');
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ البناء'));
    await tester.pumpAndSettle();
    expect(store.apps.length, 1);
    expect(find.text('تطبيقي الجديد'), findsWidgets);
    expect(find.text('● جاري تجهيز المسودة'), findsOneWidget);

    await tester.tap(find.text('→ رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('١'), findsWidgets);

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
    final store = AppsStore.memory();
    store.bindUser('user-a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    store.create(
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
    final store = AppsStore.memory();
    store.bindUser('user-a');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final ids = {
      for (var i = 0; i < 5; i++)
        store
            .create(
              name: 'تطبيق',
              template: AppTemplate.store,
              components: AppTemplate.store.components,
            )
            .id,
    };
    expect(ids.length, 5);
    final first = ids.first;
    store.remove(first);
    expect(store.apps.length, 4, reason: 'delete removes exactly one app');
    store.dispose();
  });
}
