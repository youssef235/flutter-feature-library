import '../../domain/entities/user_profile.dart';

/// Wire shape of a profile as the Spring Boot API exchanges it
/// (GET/PUT `/api/v1/profiles/{id}`). Isolated from the domain entity so
/// backend renames never leak past the data layer (standing rule 3).
final class UserProfileDto {
  const UserProfileDto({
    required this.id,
    required this.displayName,
    required this.email,
    this.phone,
    this.bio,
    this.avatarUrl,
  });

  final String id;
  final String displayName;
  final String email;
  final String? phone;
  final String? bio;
  final String? avatarUrl;

  factory UserProfileDto.fromJson(Map<String, dynamic> json) =>
      UserProfileDto(
        id: json['id'] as String,
        displayName: json['display_name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String?,
        bio: json['bio'] as String?,
        avatarUrl: json['avatar_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'display_name': displayName,
        'email': email,
        if (phone != null) 'phone': phone,
        if (bio != null) 'bio': bio,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      };

  UserProfile toEntity() => UserProfile(
        userId: id,
        displayName: displayName,
        email: email,
        phone: phone,
        bio: bio,
        avatarUrl: avatarUrl,
      );

  factory UserProfileDto.fromEntity(UserProfile profile) => UserProfileDto(
        id: profile.userId,
        displayName: profile.displayName,
        email: profile.email,
        phone: profile.phone,
        bio: profile.bio,
        avatarUrl: profile.avatarUrl,
      );
}
