import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeAuthRepository', () {
    final repo = FakeAuthRepository(latency: const Duration(milliseconds: 1));

    test('signs in the seeded demo account', () async {
      final session =
          await repo.signIn(email: 'demo@app.dev', password: 'password123');
      expect(session.userId, 'u-demo');
      expect(session.email, 'demo@app.dev');
      expect(session.token, isNotEmpty);
    });

    test('rejects wrong credentials with a user-safe message', () {
      expect(
        () => repo.signIn(email: 'demo@app.dev', password: 'wrong-pass'),
        throwsA(isA<AuthException>()
            .having((e) => e.message, 'message', contains('Wrong email'))),
      );
    });

    test('registers a new account, normalizes it, rejects duplicates',
        () async {
      final session = await repo.register(
        displayName: '  Youssef ',
        email: 'NEW@App.dev',
        password: 'password123',
      );
      expect(session.email, 'new@app.dev');
      expect(session.displayName, 'Youssef');

      expect(
        () => repo.register(
            displayName: 'Again', email: 'new@app.dev', password: 'x' * 8),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
