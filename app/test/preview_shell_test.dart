import 'package:banna_app/shell/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tabs switch between the real screens, lazily', (tester) async {
    final built = <String>{};
    final tabs = previewTabs['bookings']!;
    final builders = <String, WidgetBuilder>{
      for (final t in tabs)
        t.route: (_) {
          built.add(t.route);
          return Center(child: Text('screen ${t.route}'));
        },
    };
    await tester.pumpWidget(
      MaterialApp(
        home: PreviewShell(tabs: tabs, builders: builders),
      ),
    );
    expect(built, {'/booking-home'});
    await tester.tap(find.text('حجوزاتي'));
    await tester.pump();
    expect(built, {'/booking-home', '/my-bookings'});
    expect(find.text('screen /my-bookings'), findsOneWidget);
    await tester.tap(find.text('حسابي'));
    await tester.pump();
    expect(find.text('screen /profile'), findsOneWidget);
  });

  testWidgets('no screens for the selection: an honest note, not a blank', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PreviewShell(tabs: const [], builders: const {}),
      ),
    );
    expect(find.byKey(const Key('preview_no_screens')), findsOneWidget);
    expect(find.textContaining('مالهاش شاشات'), findsOneWidget);
  });

  test('tabsWithRoutes keeps only tabs whose route is registered', () {
    final all = previewTabs['store']!;
    expect(tabsWithRoutes(all, ['/store', '/profile']).map((t) => t.route), [
      '/store',
      '/profile',
    ]);
    expect(tabsWithRoutes(all, const <String>[]), isEmpty);
    expect(tabsWithRoutes(all, all.map((t) => t.route)).length, all.length);
  });

  testWidgets('the shell lists only the tabs whose features are registered', (
    tester,
  ) async {
    final all = previewTabs['store']!;
    final builders = <String, WidgetBuilder>{
      '/store': (_) => const Text('catalog'),
      '/store-cart': (_) => const Text('cart'),
    };
    await tester.pumpWidget(
      MaterialApp(
        home: PreviewShell(
          tabs: tabsWithRoutes(all, builders.keys),
          builders: builders,
        ),
      ),
    );
    expect(find.text('الرئيسية'), findsOneWidget);
    // The store nav is the approved four tabs, and only the ones whose route
    // is registered are drawn.
    expect(find.text('الأقسام'), findsNothing);
    expect(find.text('المفضلة'), findsNothing);
    expect(find.text('حسابي'), findsNothing);
  });
}
