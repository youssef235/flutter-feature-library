import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart' show NavigatorState;

import 'connector.dart';

/// What a store part gets from the host: the bus, the mounted features and
/// the signed-in user's id.
final class StoreWiring {
  const StoreWiring({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
    this.navigator = _noNavigator,
    this.apiClient,
    this.customerName,
  });

  /// The host navigator, or null before it exists.
  final NavigatorState? Function() navigator;

  /// The build's API client, null in a host with no backend.
  final HttpApiClient? apiClient;

  final EventBus eventBus;
  final List<FeatureModule> features;

  /// The signed-in user's id, or null while signed out.
  final String? Function() sessionUserId;

  /// The signed-in customer's name, or null when the host has none. Read by
  /// the screens that greet the customer, so a real build says what the
  /// preview says instead of a placeholder.
  final String? Function()? customerName;

  /// The mounted feature of type [T], or null when it is not composed.
  T? feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;
}

NavigatorState? _noNavigator() => null;

/// One piece of the store wiring that imports only the feature packages it
/// touches (one package, or the two a link joins). A build composes only the
/// parts whose packages it carries (docs/feature-factories.json,
/// connectors.store.parts), so a package that is not selected is not
/// imported, not exported and not built.
abstract class StorePart {
  const StorePart();

  /// The feature whose per-user data [loadFor] loads. The host can then load
  /// one screen's data without waking every store feature (the preview used
  /// to fire seven calls at once on open). Links between features leave it
  /// null: they load nothing.
  String? get featureId => null;

  /// Registers this part's listeners.
  void mount(StoreWiring w) {}

  /// Loads this part's per-user data.
  void loadFor(StoreWiring w, String uid) {}

  /// Loads the entry feature's data when its route opens empty.
  void ensureEntryLoaded(StoreWiring w) {}
}

/// The store connector built from a list of [StorePart]s. It imports no
/// feature package: each part does. Every partner stays optional, as in the
/// full connector: a part whose feature is not mounted does nothing.
class ComposedStoreConnector extends Connector {
  ComposedStoreConnector({
    required EventBus eventBus,
    required List<FeatureModule> features,
    required String? Function() sessionUserId,
    NavigatorState? Function() navigator = _noNavigator,
    HttpApiClient? apiClient,
    String? Function()? customerName,
    required this.parts,
  }) : _wiring = StoreWiring(
         eventBus: eventBus,
         features: features,
         sessionUserId: sessionUserId,
         navigator: navigator,
         apiClient: apiClient,
         customerName: customerName,
       );

  final List<StorePart> parts;
  final StoreWiring _wiring;

  @override
  String get id => 'store';

  /// Mounted whenever the store catalog is composed; every other store
  /// feature is an optional partner.
  @override
  Set<String> get requires => const {'store_catalog'};

  @override
  void mount() {
    for (final p in parts) {
      p.mount(_wiring);
    }
  }

  /// Data a screen needs besides its own. The catalog draws its hearts from
  /// the favourites, so opening the catalog must read them too: measured on
  /// the live store, a hearted product was saved (POST 200) and came back
  /// empty after a reload, because the catalog was the only part loaded and
  /// no /favorites call was ever made again.
  static const Map<String, List<String>> companions = {
    'store_catalog': ['store_favorites'],
  };

  /// Loads one feature's data alone, so a screen pays only for itself - plus
  /// the companions that screen cannot be right without.
  @override
  bool loadFeature(String featureId, String uid) {
    var matched = false;
    final wanted = {featureId, ...?companions[featureId]};
    for (final p in parts) {
      final id = p.featureId;
      if (id == null || !wanted.contains(id)) continue;
      p.loadFor(_wiring, uid);
      if (id == featureId) matched = true;
    }
    return matched;
  }

  /// Loads the store group's per-user data. The payment screen loads its
  /// methods with total 0 until a checkout supplies a real total.
  @override
  void loadFor(String uid) {
    for (final p in parts) {
      p.loadFor(_wiring, uid);
    }
  }

  @override
  String? get entryFeatureId => 'store_catalog';

  @override
  void ensureEntryLoaded() => ensureCatalogLoaded();

  /// The catalog entry route (re)loads when it opens without content.
  void ensureCatalogLoaded() {
    for (final p in parts) {
      p.ensureEntryLoaded(_wiring);
    }
  }
}
