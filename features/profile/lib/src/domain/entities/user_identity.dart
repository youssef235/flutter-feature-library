/// The minimal identity the profile feature needs from whichever feature
/// owns authentication.
///
/// Features never import each other (composability contract), so the host
/// app maps the auth feature's session onto this type and hands it to
/// `ProfileFeature.onUserSignedIn`.
final class UserIdentity {
  const UserIdentity({
    required this.userId,
    required this.email,
    required this.displayName,
  });

  final String userId;
  final String email;
  final String displayName;

  @override
  bool operator ==(Object other) =>
      other is UserIdentity &&
      other.userId == userId &&
      other.email == email &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(userId, email, displayName);
}
