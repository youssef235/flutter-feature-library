import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:material_ui/material_ui.dart';

import 'connector.dart';

/// Host wiring for the core features without the profile (auth, settings,
/// theme_mode). [CoreConnector] adds the profile on top; an app composed
/// without the profile feature mounts this class and imports no profile code.
///
/// Rule 11: these features never import each other, so the host maps their
/// events onto each other's incoming contracts. This class holds that
/// mapping so `main.dart` (and later the generated entry point) can mount it
/// in one call. Anything that touches widget state is passed in as a
/// callback; behaviour is identical to the inline wiring it replaced.
base class PlainCoreConnector extends Connector {
  PlainCoreConnector({
    required this.eventBus,
    required this.features,
    required this.apiClient,
    required this.navigator,
    required this.onSessionStarted,
    required this.onSessionEnding,
    required this.onSessionEnded,
    required this.onSettingsApplied,
    required this.onLightChanged,
    this.embedded = false,
  });

  /// True inside the embedded preview (an iframe): there is no platform
  /// session in that page, so a sign-out request only returns to the tabs.
  final bool embedded;

  final EventBus eventBus;
  final List<FeatureModule> features;
  final HttpApiClient? apiClient;

  /// The host navigator, or null before it exists.
  final NavigatorState? Function() navigator;

  /// Called after the bearer token is stamped and the profile is told who
  /// signed in. The host continues with the rest of its sign-in routine
  /// (lazy groups, template features, navigation) in the same listener.
  final void Function(AuthSession session) onSessionStarted;

  /// Called after the bearer token is cleared and before the profile is
  /// reset: the host forgets its session id and loaded groups.
  final void Function() onSessionEnding;

  /// Called last, after the profile is reset: the host shows the sign-in
  /// screen. Order is bearer, onSessionEnding, profile reset, onSessionEnded,
  /// the same as the inline wiring this replaced.
  final void Function() onSessionEnded;

  /// The user's saved preferences changed: apply theme and locale.
  final void Function(ThemeMode mode, Locale locale) onSettingsApplied;

  /// The theme_mode feature resolved a light (true) or dark (false) choice.
  final void Function(bool light) onLightChanged;

  @override
  String get id => 'core';

  /// Core wiring is always mounted.
  @override
  Set<String> get requires => const <String>{};

  /// Hook: the session started and the bearer is stamped. The profile
  /// subclass tells its feature who signed in; the base does nothing.
  void onIdentityKnown(AuthSession session) {}

  /// Hook: the session ended. The profile subclass resets its feature.
  void onIdentityCleared() {}

  /// Hook: extra listeners (the profile's sign-out request).
  void mountProfileEvents() {}

  /// A sign-out request from a screen (the profile's button, the More
  /// list). Inside an app preview the signed-in account is the platform
  /// owner's, not the previewed app's customer: signing out there only
  /// leaves the preview and never ends the owner's platform session.
  void handleSignOutRequest() {
    final nav = navigator();
    if (embedded) {
      nav?.popUntil((route) => route.isFirst);
      return;
    }
    var inPreview = false;
    nav?.popUntil((route) {
      inPreview = route.settings.name?.startsWith('/preview/') ?? false;
      return true;
    });
    if (inPreview) {
      nav?.pop();
      return;
    }
    _feature<AuthFeature>()?.cubit.signOut();
  }

  T? _feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;

  /// Registers every listener. Call once, at the point in the host's startup
  /// where the original inline listeners were registered.
  @override
  void mount() {
    // A 401 on a signed-in request means the session is over: sign out and
    // show the sign-in screen with an explanation, not a generic error.
    apiClient?.onSessionExpired = () {
      _feature<AuthFeature>()?.cubit.signOut(message: sessionExpiredMessage);
    };

    eventBus.on<UserSignedIn>().listen((event) {
      // The backend verifies this JWT on every feature call; the host
      // stamps it on the shared client so features never handle tokens.
      apiClient?.bearerToken = event.session.token;
      onIdentityKnown(event.session);
      onSessionStarted(event.session);
    });

    mountProfileEvents();

    eventBus.on<UserSignedOut>().listen((event) {
      apiClient?.bearerToken = null;
      onSessionEnding();
      onIdentityCleared();
      onSessionEnded();
    });

    // The settings feature emits; the host applies theme and locale.
    eventBus.on<SettingsUpdated>().listen((event) {
      onSettingsApplied(switch (event.settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      }, Locale(event.settings.language));
    });

    // Optional theme_mode feature: the host maps the choice onto the theme.
    eventBus.on<ThemeModeChanged>().listen((event) {
      onLightChanged(switch (event.mode) {
        AppearanceMode.light => true,
        AppearanceMode.dark => false,
        AppearanceMode.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.light,
      });
    });
  }
}
