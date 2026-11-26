import '../entities/auth_session.dart';

/// A rejected auth call. [message] is safe to show to the user.
final class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => 'AuthException: $message';
}

/// Where sessions come from.
///
/// The contract mirrors the platform's Spring Boot backend
/// (`POST /api/v1/auth/login` and `/register`), so
/// [SpringBootAuthRepository] is the production implementation and
/// [FakeAuthRepository] keeps previews and tests backend-free. A host injects
/// either into `AuthFeature` without touching UI or logic code.
///
/// `identifier` is whatever the mounted `AuthConfig.identifierMode` asks
/// for: an email, a phone number or a username. The current backend
/// contract is email-shaped, so [SpringBootAuthRepository] sends it under
/// the `email` wire key; non-email modes are served by
/// [FakeAuthRepository] until the backend grows matching endpoints.
abstract interface class AuthRepository {
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
  });
  Future<AuthSession> register({
    required String displayName,
    required String identifier,
    required String password,
  });
  Future<void> signOut();
}
