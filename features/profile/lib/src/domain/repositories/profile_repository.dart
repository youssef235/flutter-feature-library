import '../entities/user_identity.dart';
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

/// A repository that keeps its data in memory and can be seeded with the
/// identity a template preview shows. The server repository does not
/// implement it: in a generated app the preview identity comes from the host,
/// so the branch that seeds a demo store compiles everywhere and runs only
/// where a demo store exists.
abstract interface class SeededProfileRepository {
  void registerIdentity(UserIdentity identity);
}
