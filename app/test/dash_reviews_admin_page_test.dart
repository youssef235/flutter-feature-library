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
      body: DashReviewsAdminPage(
        t: Dash.of(context),
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
  ),
);

void main() {
  testWidgets('shows the count and says the fields are not published', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..reviewsPage = const Paged(items: [], page: 0, size: 20, total: 9);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(api.calls, contains('reviews:0'));
    expect(find.text('٩'), findsOneWidget);
    expect(find.textContaining('مش منشورة'), findsOneWidget);
    // No invented columns for a review the server sent no fields for.
    expect(find.text('النص'), findsNothing);
    expect(find.text('النجوم'), findsNothing);
  });

  testWidgets('a failed call offers a retry', (tester) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('جرّب تاني'), findsOneWidget);
  });
}
