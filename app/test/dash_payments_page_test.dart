import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

void main() {
  testWidgets('إعدادات الدفع opens on its own address and draws its keys form', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('u1');
    final app = await tester.runAsync(
      () => store.create(
        name: 'متجر ورد',
        template: AppTemplate.store,
        components: const ['auth', 'store_catalog', 'store_payment'],
      ),
    );
    await tester.runAsync(() => store.load());

    await tester.pumpWidget(
      MaterialApp(
        home: DashStorePage(
          route: StoreRoute(app!.id, StorePageKind.payments),
          store: store,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text('إعدادات الدفع'), findsWidgets);
    expect(find.text('مفاتيح Paymob'), findsOneWidget);
    expect(tester.takeException(), isNull);
    store.dispose();
  });
}
