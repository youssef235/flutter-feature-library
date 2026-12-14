import 'package:banna_app/auth/google_sign_in.dart';
import 'package:banna_app/ui/platform_auth_shell.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every problem has its own words, in both languages', () {
    const arabic = AuthCopy(true);
    const english = AuthCopy(false);

    for (final problem in GoogleSignInProblem.values) {
      final failure = GoogleSignInFailure(problem, 'code/x');
      expect(arabic.googleFailure(failure), isNotEmpty);
      expect(english.googleFailure(failure), isNotEmpty);
      expect(
        arabic.googleFailure(failure),
        isNot(english.googleFailure(failure)),
      );
    }
  });

  test("the provider's own code and message travel with the failure", () {
    const failure = GoogleSignInFailure(
      GoogleSignInProblem.unauthorizedOrigin,
      'origin_mismatch',
      'The given origin is not allowed for the given client ID.',
    );

    final text = const AuthCopy(true).googleFailureDetail(failure);
    expect(text, contains('Authorized JavaScript origins'));
    expect(text, contains('origin_mismatch'));
    expect(text, contains('The given origin is not allowed'));
    expect(text, isNot(const AuthCopy(true).googleFailed));
  });

  test('a build without a client id says so instead of pretending', () {
    expect(googleWebClientId, isNotEmpty);
    const failure = GoogleSignInFailure(GoogleSignInProblem.notConfigured);
    expect(const AuthCopy(false).googleFailure(failure), isNotEmpty);
    expect(
      const AuthCopy(false).googleFailure(failure),
      isNot(const AuthCopy(false).googleFailed),
    );
  });
}
