import 'package:app_core/app_core.dart';

import 'domain/entities/auth_session.dart';

/// Emitted when a login or registration succeeds.
final class UserSignedIn extends AppEvent {
  const UserSignedIn(this.session);
  final AuthSession session;
}

/// Emitted when the active session ends.
final class UserSignedOut extends AppEvent {
  const UserSignedOut();
}

/// Emitted when an auth attempt fails. Carries a user-safe message.
final class AuthFailed extends AppEvent {
  const AuthFailed(this.message);
  final String message;
}
