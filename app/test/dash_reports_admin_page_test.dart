import 'package:banna_app/apps_store.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/ui/dash/admin_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_owner_admin_api.dart';
import 'support/memory_apps_api.dart';

AppProject _app() => AppProject(
  id: 'app-1234',
  name: 'متجر ورد',
  templateId: 'store',
  components: const ['store_catalog'],
  createdAt: 0,
);

void main() {
  testWidgets('the report shows the four server counts in Arabic digits', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..summaryValue = const OwnerSummary(
        customers: 128,
        orders: 45,
        bookings: 12,
        reviews: 7,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashReportsAdminPage(
              t: Dash.of(context),
              app: _app(),
              store: AppsStore.memory(api: MemoryAppsApi()),
              api: api,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(api.calls, contains('summary'));
    expect(find.text('١٢٨'), findsOneWidget);
    expect(find.text('٤٥'), findsOneWidget);
    expect(find.text('١٢'), findsOneWidget);
    expect(find.text('٧'), findsOneWidget);
  });

  testWidgets('a failed summary offers a retry', (tester) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashReportsAdminPage(
              t: Dash.of(context),
              app: _app(),
              store: AppsStore.memory(api: MemoryAppsApi()),
              api: api,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('جرّب مجددًا'), findsOneWidget);
  });
}
