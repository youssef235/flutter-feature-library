/// An authenticated user session, shared with the host app and other
/// features through the event bus.
final class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.token,
  });

  final String userId;
  final String email;
  final String displayName;

  /// Bearer token features can attach to API calls through the host's
  /// configured `ApiClient`.
  final String token;

  @override
  bool operator ==(Object other) =>
      other is AuthSession &&
      other.userId == userId &&
      other.email == email &&
      other.displayName == displayName &&
      other.token == token;

  @override
  int get hashCode => Object.hash(userId, email, displayName, token);
}
