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

Widget _page(FakeOwnerAdminApi api) => MaterialApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: DashTeamAdminPage(
        t: Dash.of(context),
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
  ),
);

void main() {
  testWidgets('a role id is shown as its label from the roles list', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..teamList = const [
        OwnerTeamMember(
          id: 'm1',
          email: 'mona@x.com',
          displayName: 'منى',
          role: 'cashier',
          createdAt: '2026-11-30T10:00:00Z',
        ),
      ]
      ..rolesList = const [
        OwnerRole(
          id: 'cashier',
          label: 'كاشير',
          assignable: true,
          note: '',
        ),
      ];
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(api.calls, contains('team'));
    expect(find.text('منى'), findsOneWidget);
    expect(find.text('كاشير'), findsOneWidget);
    expect(find.text('cashier'), findsNothing);
  });

  testWidgets('a role with no label keeps its id instead of a blank cell', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..teamList = const [
        OwnerTeamMember(
          id: 'm2',
          email: '',
          displayName: '',
          role: 'mystery',
          createdAt: '',
        ),
      ];
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    // No name and no email: the id stands in, and the role id is not lost.
    expect(find.text('m2'), findsOneWidget);
    expect(find.text('mystery'), findsOneWidget);
  });

  testWidgets('a failed team call offers a retry', (tester) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('جرّب تاني'), findsOneWidget);
  });
}
