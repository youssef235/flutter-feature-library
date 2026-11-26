import 'package:app_core/app_core.dart';

import 'domain/entities/user_profile.dart';

/// Emitted when the user's profile is updated, so hosts and other features
/// (settings, home shells) can refresh what they show.
final class ProfileUpdated extends AppEvent {
  const ProfileUpdated(this.profile);

  final UserProfile profile;
}
