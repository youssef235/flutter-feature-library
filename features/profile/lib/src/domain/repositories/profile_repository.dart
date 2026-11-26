import '../entities/user_profile.dart';

/// Domain contract for profile persistence. Implementations live in
/// `data/`; the presentation layer talks to this interface only.
abstract class ProfileRepository {
  /// Loads the profile of [userId]. When no profile exists yet the
  /// implementation seeds one from the signed-in identity.
  Future<UserProfile> fetchProfile(String userId);

  /// Persists an edited profile and returns the stored version.
  Future<UserProfile> updateProfile(UserProfile profile);
}
