import 'package:app_core/app_core.dart';

import 'connector.dart';

/// What a store part gets from the host: the bus, the mounted features and
/// the signed-in user's id.
final class StoreWiring {
  const StoreWiring({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;

  /// The signed-in user's id, or null while signed out.
  final String? Function() sessionUserId;

  /// The mounted feature of type [T], or null when it is not composed.
  T? feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;
}

/// One piece of the store wiring that imports only the feature packages it
/// touches (one package, or the two a link joins). A build composes only the
/// parts whose packages it carries (docs/feature-factories.json,
/// connectors.store.parts), so a package that is not selected is not
/// imported, not exported and not built.
abstract class StorePart {
  const StorePart();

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
    required this.parts,
  }) : _wiring = StoreWiring(
         eventBus: eventBus,
         features: features,
         sessionUserId: sessionUserId,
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
