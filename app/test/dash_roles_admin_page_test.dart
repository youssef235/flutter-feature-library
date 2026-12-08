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
      body: DashRolesAdminPage(
        t: Dash.of(context),
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
  ),
);

void main() {
  testWidgets('each role shows the label and whether it can be given', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..rolesList = const [
        OwnerRole(id: 'owner', label: 'المالك', assignable: false, note: 'واحد بس'),
        OwnerRole(id: 'cashier', label: 'كاشير', assignable: true, note: ''),
      ];
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(api.calls, contains('roles'));
    expect(find.text('المالك'), findsOneWidget);
    expect(find.text('كاشير'), findsOneWidget);
    expect(find.text('لأ'), findsOneWidget);
    expect(find.text('أيوه'), findsOneWidget);
    // A role the server sent no note for shows a dash, not an empty cell.
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('an empty roles list says so instead of an empty table', (
    tester,
  ) async {
    await tester.pumpWidget(_page(FakeOwnerAdminApi()));
    await tester.pumpAndSettle();
    expect(find.text('السيرفر مرجّعش أدوار للتطبيق ده.'), findsOneWidget);
  });

  testWidgets('a failed roles call offers a retry', (tester) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('جرّب تاني'), findsOneWidget);
  });
}
