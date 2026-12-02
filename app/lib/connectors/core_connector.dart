import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';

import 'core_connector_base.dart';

/// [PlainCoreConnector] plus the profile feature: tells it who signed in,
/// resets it on sign-out and turns its sign-out button into a sign-out
/// request. Rule 11: the profile never imports the auth feature, so the host
/// maps the session onto its incoming contract here.
final class CoreConnector extends PlainCoreConnector {
  CoreConnector({
    required super.eventBus,
    required super.features,
    required super.apiClient,
    required super.navigator,
    required super.onSessionStarted,
    required super.onSessionEnding,
    required super.onSessionEnded,
    required super.onSettingsApplied,
    required super.onLightChanged,
    super.embedded,
  });

  ProfileFeature? get _profile =>
      features.whereType<ProfileFeature>().firstOrNull;

  @override
  void onIdentityKnown(AuthSession session) {
    _profile?.onUserSignedIn(
      UserIdentity(
        userId: session.userId,
        email: session.email,
        displayName: session.displayName,
      ),
    );
  }

  @override
  void onIdentityCleared() => _profile?.onUserSignedOut();

  @override
  void mountProfileEvents() {
    // The profile screen asks, the auth feature signs out.
    eventBus.on<ProfileSignOutRequested>().listen(
      (_) => handleSignOutRequest(),
    );
  }
}
