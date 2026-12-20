import 'package:banna_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finishing a sign-in has to land where the person can see he is signed in.
/// It used to push '/home', which is the public landing page, so a completed
/// Google sign-in left him on the marketing page with no sign of a session
/// (reported 20 Dec 2026 as "a white page and no login").
void main() {
  test('a plain sign-in lands on the person\'s own apps', () {
    expect(afterSignInRoute(null), '/apps');
  });

  test('a sign-in that started from an app link lands on that app', () {
    expect(afterSignInRoute('/app/abc'), '/app/abc');
  });

  test('the landing page is never the destination', () {
    expect(afterSignInRoute(null), isNot('/home'));
    expect(afterSignInRoute(null), isNot('/'));
  });
}
