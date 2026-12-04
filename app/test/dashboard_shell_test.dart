import 'package:banna_app/apps_store.dart';
import 'package:banna_app/dashboard_pages.dart';
import 'package:banna_app/dashboard_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _pages = [
  DashboardPage(id: 'a.one', collection: 'ones', label: 'الأول'),
  DashboardPage(id: 'a.two', collection: 'twos', label: 'التاني'),
  DashboardPage(id: 'b.three', collection: 'threes', label: 'التالت'),
];

AppProject _app(Map<String, dynamic> settings) => AppProject(
  id: 'x',
  name: 'تطبيقي',
  templateId: 't',
  components: const ['a', 'b'],
  createdAt: 0,
  settings: settings,
);

void main() {
  test('nothing saved keeps the features order and names', () {
    final r = resolveDashboard(_pages, null);
    expect(r.map((e) => e.page.id), ['a.one', 'a.two', 'b.three']);
    expect(r.map((e) => e.label), ['الأول', 'التاني', 'التالت']);
  });

  test('saved order, hidden and labels apply; unmentioned pages stay last', () {
    final r = resolveDashboard(_pages, {
      'order': ['b.three', 'ghost'],
      'hidden': ['a.one'],
      'labels': {'b.three': ' مبيعاتي ', 'a.two': '  '},
    });
    expect(r.map((e) => e.page.id), ['b.three', 'a.two']);
    expect(r.map((e) => e.label), ['مبيعاتي', 'التاني']);
  });

  testWidgets(
    'any app gets a menu from its features and an honest empty page',
    (tester) async {
      DashboardPages.loader = (features) async => _pages;
      addTearDown(() => DashboardPages.loader = null);
      await tester.binding.setSurfaceSize(const Size(900, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: DashboardShell(
            app: _app({
              'dashboard': {
                'hidden': ['a.two'],
                'labels': {'a.one': 'مبيعات'},
              },
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('مبيعات'), findsNWidgets(2));
      expect(find.byKey(const Key('shell.item.two')), findsNothing);
      expect(find.byKey(const Key('shell.empty.one')), findsOneWidget);
      await tester.tap(find.byKey(const Key('shell.item.three')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shell.empty.three')), findsOneWidget);
    },
  );
}
