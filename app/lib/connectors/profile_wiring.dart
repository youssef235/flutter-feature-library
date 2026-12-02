import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';

import 'core_connector_base.dart';

/// The profile feature: tells it who signed in, resets it on sign-out and
/// turns its sign-out button into a sign-out request. Rule 11: the profile
/// never imports the auth feature, so the host maps the session onto its
/// incoming contract here. Mixed in only when the profile is composed.
base mixin ProfileWiring on PlainCoreConnector {
  ProfileFeature? get _profile =>
      features.whereType<ProfileFeature>().firstOrNull;

  @override
  void onIdentityKnown(AuthSession session) {
    super.onIdentityKnown(session);
    _profile?.onUserSignedIn(
      UserIdentity(
        userId: session.userId,
        email: session.email,
        displayName: session.displayName,
      ),
    );
  }

  @override
  void onIdentityCleared() {
    super.onIdentityCleared();
    _profile?.onUserSignedOut();
  }

  @override
  void mountProfileEvents() {
    super.mountProfileEvents();
    // The profile screen asks, the auth feature signs out.
    eventBus.on<ProfileSignOutRequested>().listen(
      (_) => handleSignOutRequest(),
    );
  }
}
