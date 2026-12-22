import 'package:banna_app/apps_store.dart';
import 'package:banna_app/store_admin_api.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/dash/store_products_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

AppProject _app() => AppProject(
  id: 'app-1',
  name: 'متجر ورد',
  templateId: 'store',
  components: const ['store_catalog'],
  createdAt: 0,
);

void main() {
  testWidgets('the products page says a build is what puts edits in the app', (
    tester,
  ) async {
    // Measured on the live dashboard: an owner added products, the dashboard
    // listed them, and the app preview still showed the old catalogue with
    // nothing telling him a build was needed.
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashStoreProductsPage(
              t: Dash.of(context),
              app: _app(),
              store: AppsStore.memory(api: MemoryAppsApi()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('store.build.notice')), findsOneWidget);
    expect(
      find.text('التعديلات هنا بتظهر في التطبيق بعد بناء جديد.'),
      findsOneWidget,
    );
    expect(find.text('بناء'), findsOneWidget);
  });
}
