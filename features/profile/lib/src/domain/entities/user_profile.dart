/// The user's editable profile. Pure domain entity - no JSON, no Flutter.
final class UserProfile {
  const UserProfile({
    required this.userId,
    required this.displayName,
    required this.email,
    this.phone,
    this.bio,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final String email;
  final String? phone;
  final String? bio;
  final String? avatarUrl;

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? phone,
    String? bio,
    String? avatarUrl,
  }) =>
      UserProfile(
        userId: userId,
        displayName: displayName ?? this.displayName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        bio: bio ?? this.bio,
        avatarUrl: avatarUrl ?? this.avatarUrl,
      );

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.userId == userId &&
      other.displayName == displayName &&
      other.email == email &&
      other.phone == phone &&
      other.bio == bio &&
      other.avatarUrl == avatarUrl;

  @override
  int get hashCode =>
      Object.hash(userId, displayName, email, phone, bio, avatarUrl);
}
