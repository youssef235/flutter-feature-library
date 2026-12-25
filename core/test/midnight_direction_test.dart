import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the shell lays the page out in the app language', (tester) async {
    // The shell is the frame every feature screen draws inside. It was pinned
    // to right-to-left, so an English app read English words in an Arabic
    // layout: back arrows on the right, rows mirrored, labels right-aligned.
    addTearDown(AppMoney.reset);

    Future<TextDirection> directionFor(String? languageCode) async {
      if (languageCode == null) {
        AppMoney.reset();
      } else {
        AppMoney.apply(languageCode: languageCode);
      }
      await tester.pumpWidget(
        MaterialApp(
          home: MidnightScaffold(
            child: Builder(
              builder: (context) => Text(
                'x',
                textDirection: Directionality.of(context),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return tester.widget<Text>(find.text('x')).textDirection!;
    }

    expect(await directionFor(null), TextDirection.rtl);
    expect(await directionFor('en'), TextDirection.ltr);
    expect(await directionFor('ar'), TextDirection.rtl);
  });
}
