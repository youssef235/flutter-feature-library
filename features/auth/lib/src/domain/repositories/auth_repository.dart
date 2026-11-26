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
/// [FakeAuthRepository] keeps demos and tests backend-free. A host injects
/// either into `AuthFeature` without touching UI or logic code.
abstract interface class AuthRepository {
  Future<AuthSession> signIn({required String email, required String password});
  Future<AuthSession> register({
    required String displayName,
    required String email,
    required String password,
  });
  Future<void> signOut();
}
