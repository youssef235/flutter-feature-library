import 'dart:convert';

import 'package:app_core/app_core.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';

/// In-memory repository for previews, previews and tests.
///
/// Seeds one account: `user@banna.app` / `password123`.
///
/// When [store] is provided, registered accounts are persisted there so a
/// sample state survives an app restart or browser reload; without it the accounts
/// live only for the process lifetime.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    Duration latency = const Duration(milliseconds: 600),
    KeyValueStore? store,
  }) : _latency = latency,
       _store = store {
    _restore();
  }

  static const String _storeKey = 'feature_auth.fake_users.v1';

  final Duration _latency;
  final KeyValueStore? _store;

  final Map<String, _FakeUser> _users = {
    'user@banna.app': const _FakeUser(
      id: 'u-guest',
      displayName: 'مستخدم بَنّاء',
      password: 'password123',
    ),
  };

  void _restore() {
    final raw = _store?.read(_storeKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final value = entry.value as Map<String, dynamic>;
        _users[entry.key] = _FakeUser(
          id: value['id'] as String,
          displayName: value['displayName'] as String,
          password: value['password'] as String,
        );
      }
    } on FormatException {
      // Corrupted sample data: start fresh rather than crash the app.
    }
  }

  Future<void> _persist() async {
    final store = _store;
    if (store == null) return;
    final encoded = jsonEncode({
      for (final entry in _users.entries)
        entry.key: {
          'id': entry.value.id,
          'displayName': entry.value.displayName,
          'password': entry.value.password,
        },
    });
    await store.write(_storeKey, encoded);
  }

  /// Keys are normalized identifiers: trimmed, and lowercased when they
  /// look like emails (usernames and phone numbers pass through).
  static String _normalize(String identifier) {
    final trimmed = identifier.trim();
    return trimmed.contains('@') ? trimmed.toLowerCase() : trimmed;
  }

  @override
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final key = _normalize(identifier);
    final user = _users[key];
    if (user == null || user.password != password) {
      throw const AuthException('Wrong credentials.');
    }
    return AuthSession(
      userId: user.id,
      email: key,
      displayName: user.displayName,
      token: 'fake-token-${user.id}',
    );
  }

  @override
  Future<AuthSession> register({
    required String displayName,
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final key = _normalize(identifier);
    // Format validation per identifier mode is the presentation layer's
    // job (rule 12); the repository only guards the data itself.
    if (key.isEmpty) {
      throw const AuthException('Identifier is required.');
    }
    if (_users.containsKey(key)) {
      throw const AuthException(
        'An account with this identifier already exists.',
      );
    }
    final id = 'u-${_users.length + 1}';
    _users[key] = _FakeUser(
      id: id,
      displayName: displayName.trim(),
      password: password,
    );
    await _persist();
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
