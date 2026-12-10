import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart' show NavigatorState;

/// A piece of host wiring (rule 11): it maps one feature's events onto
/// another feature's incoming contract so features never import each other.
///
/// A host mounts every connector whose [requires] are all present in the
/// composed feature list. Inside a connector every other partner stays
/// optional: a missing partner is ignored without a crash.
abstract class Connector {
  /// Set by the preview when it started on the app's own sign-in screens
  /// (`?screen=login`). The customer signed in there has a real account of
  /// their own, so «تسجيل الخروج» ends it instead of explaining that a preview
  /// account cannot be ended.
  static bool previewSignOutAllowed = false;

  /// Stable name, for logs and tests. It is also the loader group whose
  /// per-user data [loadFor] loads.
  String get id;

  /// Feature ids that must be composed for this connector to be useful.
  /// Empty means always mount.
  Set<String> get requires;

  /// Registers the listeners. Call once at host startup.
  void mount();

  /// Loads this connector's group of per-user data. Default: nothing.
  void loadFor(String uid) {}

  /// Loads only the data one feature's screen needs. False when this
  /// connector has nothing for that feature, so the host falls back to the
  /// whole group.
  bool loadFeature(String featureId, String uid) => false;

  /// The feature whose entry route should (re)load when it opens, or null.
  String? get entryFeatureId => null;

  /// Loads [entryFeatureId]'s data when its entry route opens empty.
  void ensureEntryLoaded() {}
}

/// What the host hands to a connector built from the data table
/// (docs/feature-factories.json, via tools/gen_connectors.py).
final class ConnectorEnv {
  const ConnectorEnv({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
    this.navigator = _noNavigator,
    this.apiClient,
    this.restaurantId = '',
    this.restaurantName = '',
    this.customerName = _noName,
  });

  /// The build's API client, null in a host with no backend.
  final HttpApiClient? apiClient;

  final EventBus eventBus;
  final List<FeatureModule> features;

  /// The signed-in user's id, or null while signed out.
  final String? Function() sessionUserId;

  /// The host navigator, or null before it exists (default: always null).
  final NavigatorState? Function() navigator;

  /// The restaurant the app is built for. Empty outside the restaurant
  /// template. Read by the restaurant connector only.
  final String restaurantId;
  final String restaurantName;

  /// The signed-in customer's name, or null/empty before a session exists.
  /// Screens that greet the customer by name read it here, so a real build
  /// says the same words the preview does.
  final String? Function() customerName;
}

String? _noName() => null;

NavigatorState? _noNavigator() => null;
