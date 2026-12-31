/// The app bar's back control follows the app's language.
///
/// Every feature screen draws `MidnightAppBar`. Its back control announced
/// «رجوع» to a screen reader and pointed right whatever the app's language
/// was, so an English app had an Arabic label and an arrow pointing the wrong
/// way (31 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  Future<void> pumpBar(WidgetTester tester, TextDirection direction) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          // The app's own frame: an Arabic app runs right to left, an English
          // one left to right.
          textDirection: direction,
          child: Scaffold(
            body: MidnightAppBar(title: 'Saved addresses', onBack: () {}),
          ),
        ),
      ),
    );
  }

  testWidgets('an English app says Back and points left', (tester) async {
    AppMoney.apply(languageCode: 'en');
    await pumpBar(tester, TextDirection.ltr);

    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    expect(find.bySemanticsLabel('رجوع'), findsNothing);
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('an Arabic app still says رجوع and points right', (tester) async {
    AppMoney.reset();
    await pumpBar(tester, TextDirection.rtl);

    expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });
}
