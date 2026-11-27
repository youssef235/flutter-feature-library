import 'package:banna_app/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tabs switch between the real screens, lazily', (tester) async {
    var built = 0;
    final tabs = previewTabs['bookings']!;
    final builders = <String, WidgetBuilder>{
      for (final t in tabs)
        t.route: (_) {
          built++;
          return Center(child: Text('screen ${t.route}'));
        },
    };
    await tester.pumpWidget(
      MaterialApp(
        home: PreviewShell(tabs: tabs, builders: builders),
      ),
    );
    expect(built, 1);
    await tester.tap(find.text('حجوزاتي'));
    await tester.pump();
    expect(built, 2);
    expect(find.text('screen /my-bookings'), findsOneWidget);
    await tester.tap(find.text('حسابي'));
    await tester.pump();
    expect(find.text('screen /profile'), findsOneWidget);
  });
}
