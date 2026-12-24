import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/money_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// Changing the currency must never look like a conversion. The numbers the
/// owner typed stay exactly as they are and only the symbol changes, so the
/// dashboard says that before it saves, and cancelling leaves the app alone.
void main() {
  Future<AppsStore> pumpSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    late AppProject app;
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      app = await store.create(
        name: 'مطعم',
        template: AppTemplate.restaurant,
        components: const ['auth', 'catalog', 'cart'],
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MoneySection(store: store, app: store.byId(app.id)!),
          ),
        ),
      ),
    );
    await tester.pump();
    addTearDown(store.dispose);
    return store;
  }

  testWidgets('picking a currency asks first, and cancelling keeps the old one', (
    tester,
  ) async {
    final store = await pumpSection(tester);
    final app = store.byId(store.apps.first.id)!;
    final before = app.settings['currency'];

    await tester.tap(find.byKey(const Key('money.currency.SAR')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('money.currency.warning')), findsOneWidget);

    await tester.tap(find.byKey(const Key('money.currency.cancel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('money.currency.warning')), findsNothing);
    expect(store.byId(app.id)!.settings['currency'], before);
  });

  testWidgets('confirming saves the new currency', (tester) async {
    final store = await pumpSection(tester);
    final app = store.byId(store.apps.first.id)!;

    await tester.tap(find.byKey(const Key('money.currency.SAR')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('money.currency.confirm')));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['currency'], 'SAR');
  });
}
