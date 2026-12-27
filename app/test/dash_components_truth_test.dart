import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/pages/details_page.dart';
import 'package:banna_app/ui/pui.dart';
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

/// The components screen tells the truth about a save: one press is one save,
/// what the server kept is what the page shows, and a component the server
/// dropped never reads as added.
void main() {
  Future<(AppsStore, MemoryAppsApi, String)> makeApp(
    WidgetTester tester,
  ) async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    late String appId;
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final created = await store.create(
        name: 'QA من الصفر',
        template: AppTemplate.blank,
        components: const ['auth', 'notifications'],
      );
      appId = created.id;
    });
    addTearDown(store.dispose);
    return (store, api, appId);
  }

  Future<void> pumpPage(
    WidgetTester tester,
    AppsStore store,
    String appId,
  ) async {
    tester.view.physicalSize = const Size(1440, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: Pui.theme(),
        home: EditComponentsPage(
          features: <FeatureModule>[
            for (final id in componentInfo.keys) _Stub(id),
          ],
          store: store,
          appId: appId,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tapCard(WidgetTester tester, String id) async {
    final card = find.byKey(Key('component-card-$id'));
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
  }

  String labelIn(WidgetTester tester, String id) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(Key('component-card-$id')),
          matching: find.byType(Text),
        ),
      )
      .map((t) => t.data ?? '')
      .firstWhere(
        (s) => s == 'مضاف ✓' || s == 'لازمة ✓' || s == 'إضافة',
        orElse: () => '',
      );

  String noteText(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('components_note'))).data ?? '';

  testWidgets('one press saves, and the required components read as required', (
    tester,
  ) async {
    final (store, api, appId) = await makeApp(tester);
    await pumpPage(tester, store, appId);

    await tapCard(tester, 'store_coupons');
    expect(labelIn(tester, 'store_coupons'), 'مضاف ✓');
    await tester.tap(find.text('حفظ التعديلات'));
    await tester.pumpAndSettle();

    // One press, one save: no second press to send what the first one added.
    expect(api.updateCalls, 1);
    expect(
      store.byId(appId)!.components,
      containsAll(<String>['store_coupons', 'store_cart', 'store_catalog']),
    );
    expect(noteText(tester), contains('اتضافت تلقائيًا لأنها لازمة'));
    expect(labelIn(tester, 'store_cart'), 'لازمة ✓');
    expect(labelIn(tester, 'store_catalog'), 'لازمة ✓');
    expect(labelIn(tester, 'store_coupons'), 'مضاف ✓');
    expect(find.text('رجوع للتطبيق'), findsOneWidget);
  });

  testWidgets('a component the server drops is named, not shown as added', (
    tester,
  ) async {
    final (store, api, appId) = await makeApp(tester);
    api.dropFeatures.add('store_coupons');
    await pumpPage(tester, store, appId);

    await tapCard(tester, 'store_coupons');
    await tester.tap(find.text('حفظ التعديلات'));
    await tester.pumpAndSettle();

    expect(api.updateCalls, 1);
    expect(noteText(tester), contains('غير مسموحة في القالب'));
    expect(store.byId(appId)!.components, isNot(contains('store_coupons')));
    // It is not offered again: an option that can never land is not a choice.
    expect(find.byKey(const Key('component-card-store_coupons')), findsNothing);
    expect(find.text('حفظ التعديلات'), findsOneWidget);
  });
}
