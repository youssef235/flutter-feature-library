import 'package:banna_app/preview_shell.dart';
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
}
