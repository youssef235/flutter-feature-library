import 'package:banna_app/ui/platform_auth_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the Google button runs the page sign-in when one is given', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoogleSignInButton(
            copy: const AuthCopy(true),
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('auth.social.google.platform')));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('while it works the button says so and cannot be pressed again', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoogleSignInButton(
            copy: const AuthCopy(true),
            busy: true,
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('auth.social.google.busy')), findsOneWidget);
    expect(find.text(const AuthCopy(true).googleWorking), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byKey(const Key('auth.social.google.platform')));
    await tester.pump();
    expect(taps, 0, reason: 'a busy button must not start a second attempt');
  });

  testWidgets('a build without Firebase config says so instead of pretending', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GoogleSignInButton(copy: const AuthCopy(true))),
      ),
    );

    await tester.tap(find.byKey(const Key('auth.social.google.platform')));
    await tester.pump();

    expect(find.text(const AuthCopy(true).googleSoon), findsOneWidget);
  });
}
