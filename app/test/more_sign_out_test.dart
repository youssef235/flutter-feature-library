/// An app composed without the profile has no sign-out button on a profile
/// screen, so the "المزيد" list carries one. With the profile it does not
/// (the profile screen owns it).
library;

import 'package:banna_app/shell/more_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a sign-out callback alone makes the More tab exist', () {
    expect(moreRoutes({'/store': (_) => const SizedBox()}), isEmpty);
    expect(
      moreRoutes({'/store': (_) => const SizedBox()}, onSignOut: () {}),
      contains(moreRoute),
    );
  });

  testWidgets('the sign-out row is shown only with a callback and calls it', (
    tester,
  ) async {
    var out = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MoreScreen(entries: const [], onSignOut: () => out++),
      ),
    );
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    await tester.tap(find.byKey(const Key('more_sign_out')));
    expect(out, 1);

    await tester.pumpWidget(const MaterialApp(home: MoreScreen(entries: [])));
    expect(find.text('تسجيل الخروج'), findsNothing);
  });
}
