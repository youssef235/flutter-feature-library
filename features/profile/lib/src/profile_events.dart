import 'package:app_core/app_core.dart';

import 'domain/entities/user_profile.dart';

/// Emitted when the user's profile is updated, so hosts and other features
/// (settings, home shells) can refresh what they show.
final class ProfileUpdated extends AppEvent {
  const ProfileUpdated(this.profile);

  final UserProfile profile;
}

/// Emitted when the user taps sign out on the profile screen. The host
/// maps it onto its auth feature (features never import each other).
final class ProfileSignOutRequested extends AppEvent {
  const ProfileSignOutRequested();
}
