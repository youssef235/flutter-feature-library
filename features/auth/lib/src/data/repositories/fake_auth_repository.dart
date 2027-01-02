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
  Future<AuthSession> signInWithGoogleIdToken(String idToken) async {
    await Future<void>.delayed(_latency);
    if (idToken.trim().isEmpty) {
      throw const AuthException('The Google token is missing.');
    }
    // The sample repository cannot verify a Google token, so it accepts any
    // non-empty one and answers with the seeded account: previews need a
    // session, not an identity provider.
    const email = 'user@banna.app';
    final user = _users[email]!;
    return AuthSession(
      userId: user.id,
      email: email,
      displayName: user.displayName,
      token: 'fake-google-token-${user.id}',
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

  /// The code the fake hands out for a registered address, so a preview and a
  /// test can walk the whole reset without a mailbox.
  static const String resetCode = '123456';

  /// Codes issued by [requestPasswordReset], keyed by normalized email.
  final Map<String, String> _resetCodes = {};

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await Future<void>.delayed(_latency);
    final key = _normalize(email);
    // The real server answers 202 for an unknown address too, so the screen
    // cannot tell who has an account. Only a known address gets a code.
    if (_users.containsKey(key)) _resetCodes[key] = resetCode;
  }

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_latency);
    final key = _normalize(email);
    if (_resetCodes[key] == null) {
      throw const AuthException(
        'لا يوجد طلب لاستعادة هذا البريد.',
        code: 'reset_missing',
      );
    }
    if (_resetCodes[key] != code.trim()) {
      throw const AuthException(
        'الكود غلط أو انتهت صلاحيته. اطلب كود جديد من صاحب التطبيق.',
        code: 'reset_code_wrong',
      );
    }
    if (newPassword.length < 8) {
      throw const AuthException(
        'كلمة المرور ٨ حروف على الأقل.',
        code: 'password_too_short',
      );
    }
    final user = _users[key]!;
    _users[key] = _FakeUser(
      id: user.id,
      displayName: user.displayName,
      password: newPassword,
    );
    _resetCodes.remove(key);
    await _persist();
  }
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
