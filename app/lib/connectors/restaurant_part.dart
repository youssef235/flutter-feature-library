import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart' show NavigatorState;

import 'connector.dart';

/// What a restaurant part gets from the host: the bus, the mounted features,
/// the signed-in user's id, the host navigator and the restaurant it shows.
final class RestaurantWiring {
  const RestaurantWiring({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
    required this.navigator,
    required this.restaurantId,
    required this.restaurantName,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;

  /// The signed-in user's id, or null while signed out.
  final String? Function() sessionUserId;

  /// The host navigator, or null before it exists.
  final NavigatorState? Function() navigator;

  /// Empty means the catalog is not told which restaurant to load.
  final String restaurantId;
  final String restaurantName;

  /// The mounted feature of type [T], or null when it is not composed.
  T? feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;
}

/// One piece of the restaurant wiring that imports only the feature packages
/// it touches (one package, or the two a link joins). A build composes only
/// the parts whose packages it carries (docs/feature-factories.json,
/// connectors.restaurant.parts), so a package that is not selected is not
/// imported, not exported and not built.
abstract class RestaurantPart {
  const RestaurantPart();

  /// Registers this part's listeners.
  void mount(RestaurantWiring w) {}

  /// Loads this part's per-user data.
  void loadFor(RestaurantWiring w, String uid) {}

  /// Loads the entry feature's data when its route opens empty.
  void ensureEntryLoaded(RestaurantWiring w) {}
}

/// The restaurant connector built from a list of [RestaurantPart]s. It
/// imports no feature package: each part does. Every partner stays optional:
/// a part whose feature is not mounted does nothing.
class ComposedRestaurantConnector extends Connector {
  ComposedRestaurantConnector({
    required EventBus eventBus,
    required List<FeatureModule> features,
    required String? Function() sessionUserId,
    required NavigatorState? Function() navigator,
    required String restaurantId,
    required String restaurantName,
    required this.parts,
  }) : _wiring = RestaurantWiring(
         eventBus: eventBus,
         features: features,
         sessionUserId: sessionUserId,
         navigator: navigator,
         restaurantId: restaurantId,
         restaurantName: restaurantName,
       );

  final List<RestaurantPart> parts;
  final RestaurantWiring _wiring;

  @override
  String get id => 'restaurant';

  /// Mounted whenever the menu is composed; every other feature is optional.
  @override
  Set<String> get requires => const {'catalog'};

  @override
  void mount() {
    for (final p in parts) {
      p.mount(_wiring);
    }
  }

  /// The restaurant group's per-user data.
  @override
  void loadFor(String uid) {
    for (final p in parts) {
      p.loadFor(_wiring, uid);
    }
  }

  @override
  String? get entryFeatureId => 'catalog';

  @override
  void ensureEntryLoaded() => ensureCatalogLoaded();

  /// The menu loads its restaurant when its entry route opens without
  /// content (initial or failed) and a restaurant id is known.
  void ensureCatalogLoaded() {
    for (final p in parts) {
      p.ensureEntryLoaded(_wiring);
    }
  }
}
