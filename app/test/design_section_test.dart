import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/design_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The design section on the app's page: one circle per colour, saved on the
/// spot, and a small mark when the card would disappear into the page.
void main() {
  Future<(AppsStore, AppProject)> _setup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    final app = await tester.runAsync(
      () => store.create(
        name: 'متجر ورد',
        template: AppTemplate.store,
        components: AppTemplate.store.components,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DesignSection(store: store, app: app!),
          ),
        ),
      ),
    );
    await tester.pump();
    return (store, app);
  }

  testWidgets('a card colour close to the page warns and still saves', (
    tester,
  ) async {
    final (store, app) = await _setup(tester);

    await tester.tap(find.byKey(const Key('design.card')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('custom_color_hex')),
      'F6F2EA',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('custom_color_use')));
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['cardColor'], '#F6F2EA');
    // The same tone as the light page: the circles say so before a build.
    expect(find.byKey(const Key('design.card.warn-mark')), findsOneWidget);
    expect(find.byKey(const Key('design.card.warning')), findsOneWidget);
  });

  testWidgets('picking a readable card colour leaves no warning', (
    tester,
  ) async {
    final (store, app) = await _setup(tester);

    await tester.tap(find.byKey(const Key('design.card')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('custom_color_hex')),
      'FFFFFF',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('custom_color_use')));
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['cardColor'], '#FFFFFF');
    expect(find.byKey(const Key('design.card.warn-mark')), findsNothing);
    expect(find.byKey(const Key('design.card.warning')), findsNothing);
  });

  testWidgets('the dark chip saves the mode with the rest of the look', (
    tester,
  ) async {
    final (store, app) = await _setup(tester);

    await tester.tap(find.byKey(const Key('design.mode.dark')));
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['themeMode'], 'dark');
    expect(find.byKey(const Key('design.preview')), findsOneWidget);
  });
}
