import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/admin_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  testWidgets('no HTTP api: the page says so instead of showing zeros', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = AppProject(
      id: 'a1',
      name: 'مطعم',
      templateId: 'restaurant',
      components: const ['catalog'],
      createdAt: 0,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOverviewPage(
              t: Dash.of(context),
              app: app,
              store: store,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // No orders, no bookings, no customer accounts: there is no number to
    // read, so the page says that instead of drawing four zeros.
    expect(
      find.text(
        'لا توجد أرقام للعرض بعد: هذا التطبيق ليس فيه مبيعات ولا حجوزات '
        'ولا حسابات عملاء.',
      ),
      findsOneWidget,
    );
    expect(find.text('٠'), findsNothing);
  });
}
