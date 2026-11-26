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
      AuthFeature()
        ..init(FeatureContext(
            eventBus: EventBus(), storage: InMemoryKeyValueStore()))
    ];
    await tester.pumpWidget(MaterialApp(
        home: HomeScreen(features: features, store: store)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.apps.length, 2);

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
    expect(store.apps.length, 3);
    expect(find.text('تطبيقي الجديد'), findsWidgets);
    expect(find.text('● قيد البناء'), findsOneWidget);

    await tester.tap(find.text('→ رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('٣'), findsWidgets);

    await tester.tap(find.text('المساعدة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إزاي أبدأ تطبيق جديد؟'));
    await tester.pump();
    expect(find.textContaining('اختار قالب'), findsOneWidget);
    store.dispose();
  });
}
