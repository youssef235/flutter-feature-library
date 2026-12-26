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
  testWidgets('an app with no reviews says so and still shows the server\'s '
      'own total', (tester) async {
    final api = FakeOwnerAdminApi()
      ..reviewsPage = const Paged(items: [], page: 0, size: 50, total: 0);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(api.calls, contains('reviews:0'));
    expect(find.text('لا توجد مراجعات على هذا التطبيق حتى الآن.'), findsOneWidget);
    expect(find.text('إجمالي المراجعات: ٠'), findsOneWidget);
    // No table, so no invented columns for rows that do not exist.
    expect(find.text('النجوم'), findsNothing);
  });

  testWidgets('a review draws the fields the server sends, with the reply '
      'the owner wrote', (tester) async {
    final api = FakeOwnerAdminApi()
      ..reviewsPage = const Paged(
        items: [
          OwnerReview(<String, String>{
            'userId': 'u9',
            'stars': '4',
            'tipEgp': '10',
            'comment': 'خدمة ممتازة',
            'createdAt': '2026-12-09T18:24:10Z',
            'bookingId': 'bk1',
            'reply': 'شكرًا يا فندم',
          }),
        ],
        page: 0,
        size: 50,
        total: 1,
      );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(find.text('٤ من ٥'), findsOneWidget);
    expect(find.text('١٠ ج'), findsOneWidget);
    expect(find.text('خدمة ممتازة'), findsOneWidget);
    expect(find.text('شكرًا يا فندم'), findsOneWidget);
    expect(find.text('تعديل الرد'), findsOneWidget);
    expect(find.text('إجمالي المراجعات: ١'), findsOneWidget);
  });

  testWidgets('a store review shows the server\'s «ago» and no tips column', (
    tester,
  ) async {
    // Measured live on the store app's dashboard: the date cell was empty
    // because a store review row carries no instant, and «البقشيش» sat there
    // as an empty booking column on a shop that never took a tip.
    final api = FakeOwnerAdminApi()
      ..reviewsPage = const Paged(
        items: [
          OwnerReview(<String, String>{
            'userId': 'u9',
            'stars': '5',
            'comment': 'خامة ممتازة والتوصيل كان سريع',
            'ago': 'الآن',
            'orderId': 'or1',
          }),
        ],
        page: 0,
        size: 50,
        total: 1,
      );
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(find.text('الآن'), findsOneWidget);
    expect(find.text('البقشيش'), findsNothing);
    expect(find.text('٥ من ٥'), findsOneWidget);
  });

  testWidgets('a failed call offers a retry', (tester) async {
    final api = FakeOwnerAdminApi()..error = Exception('boom');
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();
    expect(find.text('جرّب مجددًا'), findsOneWidget);
  });
}
