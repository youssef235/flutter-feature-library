// A walk through a built app, driven by widget finders instead of screen
// coordinates: a tap lands on the control the code names, so a slow emulator
// or a field that moved cannot turn a working flow into a red run.
//
//   flutter test integration_test/template_walk_test.dart -d emulator-5554 \
//     --dart-define=API_BASE_URL=... --dart-define=BANNA_APP_ID=... \
//     --dart-define=WALK_EMAIL=... --dart-define=WALK_PASSWORD=... \
//     --dart-define=WALK_FLOW=clinic
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:banna_app/main_generated.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('WALK_EMAIL');
  const password = String.fromEnvironment('WALK_PASSWORD');
  const flow = String.fromEnvironment('WALK_FLOW', defaultValue: 'clinic');

  testWidgets('sign in, then reach the $flow home', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    final identifier = find.byKey(const Key('auth.identifier'));
    expect(identifier, findsOneWidget,
        reason: 'the sign-in screen should show the identifier field');
    await tester.enterText(identifier, email);
    await tester.pumpAndSettle();

    final pass = find.byKey(const Key('auth.password'));
    expect(pass, findsOneWidget,
        reason: 'the sign-in screen should show the password field');
    await tester.enterText(pass, password);
    await tester.pumpAndSettle();

    // The button by its key, never by its words: this screen's submit says
    // "دخول" while its heading says "تسجيل الدخول", so tapping the last match
    // of the heading's words pressed a plain Text and the app was never asked
    // to sign in at all (run 51592272165 failed exactly that way).
    final signIn = find.byKey(const Key('auth.submit'));
    expect(signIn, findsOneWidget,
        reason: 'the sign-in screen should show its submit button');
    await tester.tap(signIn);
    await tester.pump();

    // The round trip is a real request to the backend, so wait for the screen
    // to change instead of assuming one pump is enough.
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(seconds: 1));
      if (find.textContaining('أهلًا بعودتك').evaluate().isEmpty) break;
    }
    if (find.textContaining('أهلًا بعودتك').evaluate().isNotEmpty) {
      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((s) => s.trim().isNotEmpty)
          .toList();
      fail('still on the sign-in screen after pressing the sign-in button. '
          'The screen says: $shown');
    }
    final home =
        flow == 'pharmacy' ? find.textContaining('طلباتي') : find.textContaining('مواعيدي');
    expect(home, findsWidgets,
        reason: 'after sign-in the $flow app should show its own tabs');
  });
}
