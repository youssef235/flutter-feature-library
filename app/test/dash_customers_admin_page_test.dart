import 'package:banna_app/apps_store.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/store_admin_api.dart' show Paged;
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

Widget _page(FakeOwnerAdminApi api) => MaterialApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: DashCustomersAdminPage(
        t: Dash.of(context),
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
  ),
);

void main() {
  testWidgets('a customer with no name shows a dash, not an invented one', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..customersPage = const Paged(
        items: [
          OwnerCustomer(userId: 'u1', displayName: 'منى', email: 'mona@x.com'),
          OwnerCustomer(userId: 'u2', displayName: '', email: ''),
        ],
        page: 0,
        size: 20,
        total: 2,
      );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(api.calls, contains('customers:0'));
    expect(find.text('منى'), findsOneWidget);
    expect(find.text('mona@x.com'), findsOneWidget);
    // u2 sent neither a name nor an email: two dashes, and the id still shown.
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('u2'), findsOneWidget);
  });

  testWidgets('a failed call offers a retry instead of an empty table', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('جرّب تاني'), findsOneWidget);
    expect(find.text('مفيش عملاء على التطبيق ده.'), findsNothing);
  });
}
