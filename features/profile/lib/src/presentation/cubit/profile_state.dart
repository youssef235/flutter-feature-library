import '../../domain/entities/user_profile.dart';

/// Lifecycle of the profile screen's data.
enum ProfileStatus { initial, loading, ready, saving, error }

/// Everything the presentation layer renders. Widgets read this state and
/// forward user events back to the cubit - nothing else (standing rule 12).
final class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.message,
  });

  final ProfileStatus status;
  final UserProfile? profile;

  /// User-safe error text when [status] is [ProfileStatus.error].
  final String? message;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    String? message,
  }) =>
      ProfileState(
        status: status ?? this.status,
        profile: profile ?? this.profile,
        message: message,
      );
}
