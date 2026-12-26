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

OwnerOrder _order(
  String number, {
  num total = 250,
  String status = 'placed',
  String customerName = '',
  String customerPhone = '',
  bool hasPrescription = false,
}) => OwnerOrder(
  source: 'store',
  id: 'o-$number',
  number: number,
  status: status,
  total: total,
  customerId: 'u1',
  placedAt: '2026-12-01T20:15:00Z',
  customerName: customerName,
  customerPhone: customerPhone,
  hasPrescription: hasPrescription,
);

void main() {
  testWidgets('the orders page lists what the server sent and asks for a page', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..ordersPage = Paged(
        items: [_order('#1001'), _order('#1002', total: 90)],
        page: 0,
        size: 20,
        total: 2,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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

    expect(api.calls, contains('orders:0'));
    expect(find.text('#1001'), findsOneWidget);
    expect(find.text('#1002'), findsOneWidget);
    expect(find.text('مطعم'), findsNothing);
  });

  testWidgets('the customer column is the name over the phone, never the id', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..ordersPage = Paged(
        items: [
          _order('#1001', customerName: 'يوسف نادر', customerPhone: '+201122118779'),
          _order('#1002'),
        ],
        page: 0,
        size: 20,
        total: 2,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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

    expect(find.text('يوسف نادر'), findsOneWidget);
    expect(find.text('+201122118779'), findsOneWidget);
    // An order the server sent no customer for reads as a dash, and the
    // account id is never drawn as if it were a name.
    expect(find.text('u1'), findsNothing);
    expect(find.text('—'), findsWidgets);
  });

  testWidgets('one page of a longer list: next is live, previous is not', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..ordersPage = Paged(
        items: [_order('#1001')],
        page: 0,
        size: 20,
        total: 45,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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

    // The count is the server's: 1–20 of 45, with the next page reachable.
    expect(find.textContaining('من ٤٥'), findsOneWidget);
    final prev = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'السابق'),
    );
    final next = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'التالي'),
    );
    expect(prev.onPressed, isNull);
    expect(next.onPressed, isNotNull);
  });

  testWidgets('a failed call says so and offers a retry', (tester) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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

  testWidgets('a preparing order is cancelled from its row, after a '
      'confirmation, and the row shows the new state', (tester) async {
    final api = FakeOwnerAdminApi()
      ..ordersPage = Paged(
        items: [_order('#1001', status: 'PREPARING')],
        page: 0,
        size: 20,
        total: 1,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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
    expect(find.text('قيد التحضير'), findsOneWidget);

    // The row's own action, then the cancel entry inside it.
    await tester.tap(find.byKey(const Key('orders.status.o-#1001')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء الطلب').last);
    await tester.pumpAndSettle();

    // Nothing is sent before it is confirmed.
    expect(api.calls.where((c) => c.startsWith('setOrderStatus')), isEmpty);
    expect(find.textContaining('سيُلغى الطلب نهائيًا'), findsOneWidget);

    await tester.tap(find.text('الغي الطلب'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('setOrderStatus:o-#1001:CANCELED'));
    expect(find.text('ملغية'), findsOneWidget);
    expect(find.text('قيد التحضير'), findsNothing);
  });

  testWidgets('an order with a prescription offers it, and only then', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..ordersPage = Paged(
        items: [_order('#1001', hasPrescription: true), _order('#1002')],
        page: 0,
        size: 20,
        total: 2,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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

    // Only the order that has one offers the button, and nothing was read
    // until the owner pressed it.
    expect(
      find.byKey(const Key('orders.prescription.o-#1001')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('orders.prescription.o-#1002')), findsNothing);
    expect(api.calls.where((c) => c.startsWith('orderPrescription')), isEmpty);

    await tester.tap(find.byKey(const Key('orders.prescription.o-#1001')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('orderPrescription:o-#1001'));
    expect(find.byKey(const Key('prescription.dialog')), findsOneWidget);
    expect(find.textContaining('روشتة الطلب #1001'), findsOneWidget);
  });

  testWidgets('the owner deletes the photo and the row stops offering it', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..ordersPage = Paged(
        items: [_order('#1001', hasPrescription: true)],
        page: 0,
        size: 20,
        total: 1,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: DashOrdersAdminPage(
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
    await tester.tap(find.byKey(const Key('orders.prescription.o-#1001')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('prescription.delete')), findsOneWidget);

    // After the delete the reload answers with no photo on the order.
    api.ordersPage = Paged(
      items: [_order('#1001')],
      page: 0,
      size: 20,
      total: 1,
    );
    await tester.tap(find.byKey(const Key('prescription.delete')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('deleteOrderPrescription:o-#1001'));
    expect(find.byKey(const Key('prescription.dialog')), findsNothing);
    expect(
      find.byKey(const Key('orders.prescription.o-#1001')),
      findsNothing,
    );
  });
}
