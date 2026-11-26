import 'package:app_core/app_core.dart';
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

    group('demo-mode regressions', () {
    test('a freshly registered account can sign in immediately', () async {
      final repo =
          FakeAuthRepository(latency: const Duration(milliseconds: 1));
      await repo.register(
        displayName: 'Youssef',
        email: 'youssef@example.com',
        password: 'password123',
      );

      final session = await repo.signIn(
        email: 'youssef@example.com',
        password: 'password123',
      );
      expect(session.email, 'youssef@example.com');
      expect(session.displayName, 'Youssef');
    });

    test('registered accounts survive a reload when a store is provided',
        () async {
      final store = InMemoryKeyValueStore();
      final first = FakeAuthRepository(
        latency: const Duration(milliseconds: 1),
        store: store,
      );
      await first.register(
        displayName: 'Youssef',
        email: 'youssef@example.com',
        password: 'password123',
      );

      // A new instance with the same store simulates an app restart or a
      // browser page reload: the account must still sign in.
      final afterReload = FakeAuthRepository(
        latency: const Duration(milliseconds: 1),
        store: store,
      );
      final session = await afterReload.signIn(
        email: 'youssef@example.com',
        password: 'password123',
      );
      expect(session.email, 'youssef@example.com');
      expect(session.displayName, 'Youssef');
    });
    });
  });
}
