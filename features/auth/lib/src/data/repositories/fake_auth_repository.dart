import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/auth_session.dart';

/// In-memory repository for demos, previews and tests.
///
/// Seeds one account: `demo@app.dev` / `password123`.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({Duration latency = const Duration(milliseconds: 600)})
      : _latency = latency;

  final Duration _latency;
  final Map<String, _FakeUser> _users = {
    'demo@app.dev': const _FakeUser(
      id: 'u-demo',
      displayName: 'Demo User',
      password: 'password123',
    ),
  };

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final user = _users[email.trim().toLowerCase()];
    if (user == null || user.password != password) {
      throw const AuthException('Wrong email or password.');
    }
    return AuthSession(
      userId: user.id,
      email: email.trim().toLowerCase(),
      displayName: user.displayName,
      token: 'fake-token-${user.id}',
    );
  }

  @override
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final key = email.trim().toLowerCase();
    if (key.isEmpty || !key.contains('@')) {
      throw const AuthException('Enter a valid email.');
    }
    if (_users.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    final id = 'u-${_users.length + 1}';
    _users[key] =
        _FakeUser(id: id, displayName: displayName.trim(), password: password);
    return AuthSession(
      userId: id,
      email: key,
      displayName: displayName.trim(),
      token: 'fake-token-$id',
    );
  }

  @override
  Future<void> signOut() async {}
}

final class _FakeUser {
  const _FakeUser({
    required this.id,
    required this.displayName,
    required this.password,
  });

  final String id;
  final String displayName;
  final String password;
}
