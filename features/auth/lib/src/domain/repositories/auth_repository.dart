import '../entities/auth_session.dart';

/// A rejected auth call. [message] is safe to show to the user.
final class AuthException implements Exception {
  const AuthException(this.message, {this.code = ''});

  final String message;

  /// What failed, when the failure is one the screens word themselves. Empty
  /// for a server sentence, which is shown as it came.
  final String code;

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

  /// Signs in with the ID token a Firebase Google sign-in produced.
  ///
  /// The platform backend verifies the token itself and answers with the same
  /// session body [signIn] returns. A generated app's customer pool has no
  /// such endpoint, so this is the platform repository's job.
  Future<AuthSession> signInWithGoogleIdToken(String idToken);

  /// Asks the backend to email a reset code to [email].
  ///
  /// Answers nothing on purpose: the server answers 202 whether or not the
  /// address belongs to an account, so the screen can say «لو الإيميل مسجّل،
  /// الكود في الطريق» without telling a stranger who has an account.
  Future<void> requestPasswordReset({required String email});

  /// Sets a new password with the code the app's owner issued from the
  /// dashboard. Every older session of that account dies on the server, so
  /// the customer signs in again with the new password.
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> signOut();
}
