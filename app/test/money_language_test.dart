import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/money_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The app's language is a choice, not a note saying "coming soon": the owner
/// picks English and the app's screens draw English from the same catalogues
/// the Arabic screens read.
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

  testWidgets('English is a live choice, and picking it saves en', (
    tester,
  ) async {
    final store = await pumpSection(tester);
    final app = store.byId(store.apps.first.id)!;
    expect(app.settings['language'], isNot('en'));

    // The chip is pressable: no "coming soon" label, no dead option.
    final chip = find.byKey(const Key('money.language.en'));
    expect(chip, findsOneWidget);
    expect(find.textContaining('قريبًا'), findsNothing);

    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['language'], 'en');
  });

  testWidgets('and the owner can go back to Arabic', (tester) async {
    final store = await pumpSection(tester);
    final app = store.byId(store.apps.first.id)!;

    await tester.tap(find.byKey(const Key('money.language.en')));
    await tester.pumpAndSettle();
    expect(store.byId(app.id)!.settings['language'], 'en');

    await tester.tap(find.byKey(const Key('money.language.ar-EG')));
    await tester.pumpAndSettle();
    expect(store.byId(app.id)!.settings['language'], 'ar-EG');
  });
}
