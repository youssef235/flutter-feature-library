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

/// Every admin page, mounted the way the dashboard mounts it: inside the
/// shell's scroll view. A page that throws here comes up blank on the live
/// site, which is what happened to سجل النشاط.
Widget _inShell(Widget page) => MaterialApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: SingleChildScrollView(child: page),
    ),
  ),
);

void main() {
  final cases = <String, (String, Widget Function(Dash, FakeOwnerAdminApi))>{
    'المتابعة': (
      'مفيش طلبات لسه على التطبيق ده.',
      (t, api) => DashOverviewPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
    'الطلبات': (
      'مفيش طلبات على التطبيق ده.',
      (t, api) => DashOrdersAdminPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
    'العملاء': (
      'مفيش عملاء على التطبيق ده.',
      (t, api) => DashCustomersAdminPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
    'التقارير': (
      'العملاء',
      (t, api) => DashReportsAdminPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
    'المراجعات': (
      'تقييمات العملاء اللي السيرفر رجّعها للتطبيق',
      (t, api) => DashReviewsAdminPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
    'الفريق': (
      'مفيش حد على التطبيق ده غيرك.',
      (t, api) => DashTeamAdminPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
    'الأدوار': (
      'السيرفر مرجّعش أدوار للتطبيق ده.',
      (t, api) => DashRolesAdminPage(
        t: t,
        app: _app(),
        store: AppsStore.memory(api: MemoryAppsApi()),
        api: api,
      ),
    ),
  };

  for (final entry in cases.entries) {
    final title = entry.key;
    final (marker, build) = entry.value;
    testWidgets('$title: title, content and no exception inside the shell', (
      tester,
    ) async {
      await tester.pumpWidget(
        _inShell(
          Builder(builder: (context) => build(Dash.of(context), FakeOwnerAdminApi())),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // المراجعات names itself twice (page title and the counted row).
      expect(find.text(title), findsWidgets);
      expect(find.textContaining(marker), findsWidgets);
    });
  }

  testWidgets('the KPI number is the big thing on the card', (tester) async {
    final api = FakeOwnerAdminApi()
      ..summaryValue = const OwnerSummary(
        customers: 128,
        orders: 45,
        bookings: 12,
        reviews: 7,
      );
    await tester.pumpWidget(
      _inShell(
        Builder(
          builder: (context) => DashOverviewPage(
            t: Dash.of(context),
            app: _app(),
            store: AppsStore.memory(api: MemoryAppsApi()),
            api: api,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final number = tester.widget<Text>(find.text('١٢٨'));
    expect(number.style?.fontSize, greaterThanOrEqualTo(24));
    // The label is the small line, not the star.
    final label = tester.widget<Text>(find.text('العملاء'));
    expect(label.style?.fontSize, lessThanOrEqualTo(12));
    // Regression: the number used the display face and the live site drew
    // tofu boxes instead of ٠١٢٣. It has to share the label's family.
    expect(number.style?.fontFamily, label.style?.fontFamily);
    expect(number.style?.fontFamily, isNot('Alexandria'));
  });
}
