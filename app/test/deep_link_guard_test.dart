import 'package:app_core/app_core.dart';
import 'package:banna_app/ui/platform_auth_shell.dart';
import 'package:banna_app/ui/platform_login_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 23 Dec 2026: a visitor with no session opened `#/apps/<id>/overview` and saw
/// an empty page. The address stayed, no sign-in appeared, nothing said why.
/// A page that needs a session now shows the sign-in page, with one line that
/// says so, and the address is kept for after the sign-in.
AuthFeature _auth() => AuthFeature()
  ..init(
    FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
  );

Future<void> _pump(WidgetTester tester, PlatformLoginPage page) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
  await tester.pump();
}

void main() {
  testWidgets('a deep link with no session says why the sign-in page is there', (
    tester,
  ) async {
    await _pump(
      tester,
      PlatformLoginPage(auth: _auth(), notice: PlatformLoginNotice.signInToOpen),
    );

    expect(find.text(AuthCopy(true).noticeSignInToOpen), findsOneWidget);
    // The page is still the sign-in page: the form is there to use.
    expect(find.text(AuthCopy(true).submitLogin), findsWidgets);
  });

  testWidgets('a session that ended says the session ended', (tester) async {
    await _pump(
      tester,
      PlatformLoginPage(
        auth: _auth(),
        notice: PlatformLoginNotice.sessionExpired,
      ),
    );

    expect(find.text(AuthCopy(true).noticeSessionExpired), findsOneWidget);
  });

  testWidgets('a sign-in the visitor asked for carries no extra line', (
    tester,
  ) async {
    await _pump(tester, PlatformLoginPage(auth: _auth()));

    expect(find.text(AuthCopy(true).subtitleLogin), findsOneWidget);
    expect(find.text(AuthCopy(true).noticeSignInToOpen), findsNothing);
    expect(find.text(AuthCopy(true).noticeSessionExpired), findsNothing);
  });
}
