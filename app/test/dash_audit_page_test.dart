import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/audit_page.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

Widget _host(AppsStore store) => MaterialApp(
  home: Builder(
    builder: (context) =>
        Scaffold(body: DashAuditPage(t: Dash.of(context), store: store)),
  ),
);

void main() {
  testWidgets('empty log says nothing is recorded yet', (tester) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    await tester.pumpWidget(_host(store));
    await tester.pump();
    expect(find.text('سجل النشاط'), findsOneWidget);
    expect(find.text('لسه مفيش حدث متسجل على الجهاز.'), findsOneWidget);
    expect(
      find.text('أول ما تعمل تطبيق أو تعدّل حاجة، هتلاقي الحدث هنا.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('audit.filter.الكل')), findsNothing);
  });

  testWidgets('a created app shows as one row and the filter narrows it', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    await tester.runAsync(() async {
      store.bindUser('user-1');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await store.create(
        name: 'مطعم',
        template: AppTemplate.restaurant,
        components: const <String>[],
      );
    });
    await tester.pumpWidget(_host(store));
    await tester.pump();
    expect(store.activity, hasLength(1));
    expect(find.text('أُنشئ تطبيق «مطعم» على حسابك'), findsOneWidget);
    expect(find.text('١ حدث محفوظ على الجهاز، الأحدث الأول.'), findsOneWidget);
    expect(find.byKey(const Key('audit.filter.إضافة')), findsOneWidget);
    // No edit happened, so that filter is not offered.
    expect(find.byKey(const Key('audit.filter.تعديل')), findsNothing);
  });

  testWidgets('inside the shell scroll view it still renders its title', (
    tester,
  ) async {
    // Regression: a ListView here had no bounded height and threw, so the live
    // page was blank with no title and no empty state.
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashAuditPage(
                t: Dash.of(context),
                store: AppsStore.memory(api: MemoryAppsApi()),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('سجل النشاط'), findsOneWidget);
    expect(find.text('أول ما تعمل تطبيق أو تعدّل حاجة، هتلاقي الحدث هنا.'), findsOneWidget);
  });
}
