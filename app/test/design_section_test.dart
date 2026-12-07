import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/design_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The design section on the app's page: one circle per colour, saved on the
/// spot, and a small preview painted with the colours the owner picked.
void main() {
  Future<(AppsStore, AppProject)> setup(WidgetTester tester) async {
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

  testWidgets('a picked card colour saves and shows its hex', (
    tester,
  ) async {
    final (store, app) = await setup(tester);

    await tester.tap(find.byKey(const Key('design.card')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('custom_color_hex')),
      'FFF1E6',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('custom_color_use')));
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['cardColor'], '#FFF1E6');
    // The value reads left to right inside the Arabic label.
    expect(find.text('#FFF1E6'), findsOneWidget);
  });

  // Dark mode is hidden (platform_flags.dart): no dark chip, and the saved
  // mode stays light. Replaces 'the dark chip saves the mode...'.
  testWidgets('there is no dark chip, and the mode stays light', (
    tester,
  ) async {
    final (store, app) = await setup(tester);

    expect(find.byKey(const Key('design.mode.dark')), findsNothing);
    await tester.tap(find.byKey(const Key('design.mode.light')));
    await tester.pumpAndSettle();

    expect(store.byId(app.id)!.settings['themeMode'], 'light');
    expect(find.byKey(const Key('design.preview')), findsOneWidget);
  });
}
