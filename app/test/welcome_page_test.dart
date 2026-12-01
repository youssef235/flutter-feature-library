import 'package:banna_app/ui/welcome_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final w in [1200.0, 400.0]) {
    testWidgets(
      'welcome page at $w px: shows the pitch and both start buttons work',
      (t) async {
        await t.binding.setSurfaceSize(Size(w, 6000));
        addTearDown(() => t.binding.setSurfaceSize(null));
        var started = 0;
        await t.pumpWidget(
          MaterialApp(home: WelcomePage(onStart: () => started++)),
        );
        expect(
          find.text('ابنِ تطبيق موبايل\nمن مميزات جاهزة.'),
          findsOneWidget,
        );
        await t.tap(find.byKey(const Key('welcome.start')));
        await t.tap(find.byKey(const Key('welcome.start.cta')));
        expect(started, 2);
      },
    );
  }
}
