import '../../domain/entities/auth_session.dart';

/// States of the auth flow. Screens render exactly one of these.
sealed class AuthState {
  const AuthState();
}

/// No active session. [errorMessage] carries the last failure, if any.
final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.errorMessage});
  final String? errorMessage;
}

/// A sign-in or registration request is in flight.
final class AuthSubmitting extends AuthState {
  const AuthSubmitting();
}

/// A session is active.
final class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.session);
  final AuthSession session;
}
