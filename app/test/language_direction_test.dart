/// The pages the builder platform draws follow the app's language direction.
///
/// These three wrapped themselves in a right-to-left Directionality, so an
/// English app read an English page laid out for Arabic.
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:banna_app/ui/not_found_page.dart';

void main() {
  testWidgets('the not-found page follows the app direction', (tester) async {
    addTearDown(AppMoney.reset);

    Future<TextDirection> directionFor(String? languageCode) async {
      if (languageCode == null) {
        AppMoney.reset();
      } else {
        AppMoney.apply(languageCode: languageCode);
      }
      await tester.pumpWidget(MaterialApp(home: NotFoundPage(onBack: () {})));
      await tester.pump();
      return Directionality.of(tester.element(find.byType(Scaffold)));
    }

    expect(await directionFor(null), TextDirection.rtl);
    expect(await directionFor('en'), TextDirection.ltr);
  });
}
