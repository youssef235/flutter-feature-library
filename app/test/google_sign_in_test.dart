import 'package:banna_app/auth/google_sign_in.dart';
import 'package:banna_app/ui/platform_auth_shell.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a build with no Firebase values says so instead of pretending', () {
    const config = GoogleSignInConfig(
      projectId: 'banna-2-f358a',
      apiKey: '',
      authDomain: '',
      appId: '',
      messagingSenderId: '',
    );

    expect(config.isConfigured, isFalse);
    expect(config.missing, [
      'FIREBASE_API_KEY',
      'FIREBASE_AUTH_DOMAIN',
      'FIREBASE_APP_ID',
      'FIREBASE_MESSAGING_SENDER_ID',
    ]);
  });

  test('a full config is usable', () {
    const config = GoogleSignInConfig(
      projectId: 'banna-2-f358a',
      apiKey: 'key',
      authDomain: 'banna-2-f358a.firebaseapp.com',
      appId: 'app',
      messagingSenderId: 'sender',
    );

    expect(config.isConfigured, isTrue);
    expect(config.options.authDomain, 'banna-2-f358a.firebaseapp.com');
    expect(config.missing, isEmpty);
  });

  test("Firebase's codes become problems a screen can name", () {
    expect(
      FirebaseGoogleSignIn.failureFor(
        FirebaseAuthException(code: 'auth/unauthorized-domain'),
      ).problem,
      GoogleSignInProblem.unauthorizedDomain,
    );
    expect(
      FirebaseGoogleSignIn.failureFor(
        FirebaseAuthException(code: 'auth/popup-blocked'),
      ).problem,
      GoogleSignInProblem.popupBlocked,
    );
    expect(
      FirebaseGoogleSignIn.failureFor(
        FirebaseAuthException(code: 'auth/operation-not-allowed'),
      ).problem,
      GoogleSignInProblem.providerDisabled,
    );
    expect(
      FirebaseGoogleSignIn.failureFor(
        FirebaseAuthException(code: 'auth/network-request-failed'),
      ).problem,
      GoogleSignInProblem.network,
    );
    final unknown = FirebaseGoogleSignIn.failureFor(
      FirebaseAuthException(code: 'auth/something-new'),
    );
    expect(unknown.problem, GoogleSignInProblem.unknown);
    expect(unknown.code, 'auth/something-new');
  });

  test('every problem has its own words, in both languages', () {
    const arabic = AuthCopy(true);
    const english = AuthCopy(false);

    for (final problem in GoogleSignInProblem.values) {
      final failure = GoogleSignInFailure(problem, 'auth/x');
      expect(arabic.googleFailure(failure), isNotEmpty);
      expect(english.googleFailure(failure), isNotEmpty);
      expect(arabic.googleFailure(failure), isNot(english.googleFailure(failure)));
    }
  });

  test('a blocked popup tells the person what to do, not just try again', () {
    const copy = AuthCopy(false);
    final text = copy.googleFailure(
      const GoogleSignInFailure(GoogleSignInProblem.popupBlocked),
    );

    expect(text.toLowerCase(), contains('safari'));
    expect(text, isNot(copy.googleFailed));
  });

  test('a return with no result is said out loud, with its code', () {
    const copy = AuthCopy(false);
    const failure = GoogleSignInFailure(
      GoogleSignInProblem.redirectReturnedNothing,
      'auth/no-redirect-result',
      'The browser came back from Google without a Firebase result.',
    );

    final text = copy.googleFailureDetail(failure);
    expect(text, contains('no result'));
    expect(text, contains('auth/no-redirect-result'));
    expect(text, contains('without a Firebase result'));
    expect(text, isNot(copy.googleFailed));
  });

  test("Firebase's own message travels with the failure", () {
    final failure = FirebaseGoogleSignIn.failureFor(
      FirebaseAuthException(
        code: 'auth/unauthorized-domain',
        message: 'This domain is not authorized',
      ),
    );

    expect(failure.detail, 'This domain is not authorized');
    expect(
      const AuthCopy(true).googleFailureDetail(failure),
      contains('This domain is not authorized'),
    );
  });

  test('an unauthorized domain names the real cause', () {
    const copy = AuthCopy(true);
    final text = copy.googleFailure(
      const GoogleSignInFailure(
        GoogleSignInProblem.unauthorizedDomain,
        'auth/unauthorized-domain',
      ),
    );

    expect(text, contains('غير مصرّح'));
    expect(text, isNot(copy.googleFailed));
  });
}
