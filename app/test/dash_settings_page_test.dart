import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/settings_page.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  testWidgets('the settings page shows its three sections and the app facts', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = AppProject(
      id: 'a1',
      name: 'مطعم النيل',
      templateId: 'restaurant',
      components: const ['catalog', 'cart'],
      createdAt: 0,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashSettingsPage(
                t: Dash.of(context),
                app: app,
                store: store,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('إعدادات اللوحة'), findsOneWidget);
    expect(find.text('شكل التطبيق'), findsOneWidget);
    expect(find.text('صفحات الداشبورد'), findsOneWidget);
    expect(find.text('بيانات التطبيق'), findsOneWidget);
    expect(find.text('مطعم النيل'), findsOneWidget);
    expect(find.text('a1'), findsOneWidget);
    // The components count is Arabic-Indic, like every counter in the shell.
    expect(find.text('٢'), findsOneWidget);
  });
}
