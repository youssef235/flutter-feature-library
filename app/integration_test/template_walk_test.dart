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

    final signIn = find.textContaining('تسجيل الدخول');
    expect(signIn, findsWidgets, reason: 'the sign-in button should be on the screen');
    await tester.tap(signIn.last);
    await tester.pumpAndSettle(const Duration(seconds: 10));

    expect(find.textContaining('أهلًا بعودتك'), findsNothing,
        reason: 'still on the sign-in screen after pressing the sign-in button');
    final home =
        flow == 'pharmacy' ? find.textContaining('طلباتي') : find.textContaining('مواعيدي');
    expect(home, findsWidgets,
        reason: 'after sign-in the $flow app should show its own tabs');
  });
}
