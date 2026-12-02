import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart' show NavigatorState;

import 'connector.dart';

/// What a bookings part gets from the host: the bus, the mounted features,
/// the signed-in user's id and the host navigator.
final class BookingsWiring {
  const BookingsWiring({
    required this.eventBus,
    required this.features,
    required this.sessionUserId,
    required this.navigator,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;

  /// The signed-in user's id, or null while signed out.
  final String? Function() sessionUserId;

  /// The host navigator, or null before it exists.
  final NavigatorState? Function() navigator;

  /// The mounted feature of type [T], or null when it is not composed.
  T? feature<T extends FeatureModule>() => features.whereType<T>().firstOrNull;
}

/// One piece of the bookings wiring that imports only the feature packages
/// it touches (one package, or the two a link joins). A build composes only
/// the parts whose packages it carries (docs/feature-factories.json,
/// connectors.bookings.parts), so a package that is not selected is not
/// imported, not exported and not built.
abstract class BookingsPart {
  const BookingsPart();

  /// Registers this part's listeners.
  void mount(BookingsWiring w) {}

  /// Loads this part's per-user data.
  void loadFor(BookingsWiring w, String uid) {}

  /// Loads the entry feature's data when its route opens empty.
  void ensureEntryLoaded(BookingsWiring w) {}
}

/// The bookings connector built from a list of [BookingsPart]s. It
/// imports no feature package: each part does. Every partner stays optional:
/// a part whose feature is not mounted does nothing.
class ComposedBookingsConnector extends Connector {
  ComposedBookingsConnector({
    required EventBus eventBus,
    required List<FeatureModule> features,
    required String? Function() sessionUserId,
    required NavigatorState? Function() navigator,
    required this.parts,
  }) : _wiring = BookingsWiring(
         eventBus: eventBus,
         features: features,
         sessionUserId: sessionUserId,
         navigator: navigator,
       );

  final List<BookingsPart> parts;
  final BookingsWiring _wiring;

  @override
  String get id => 'bookings';

  /// Mounted whenever the booking catalog is composed; every other feature is optional.
  @override
  Set<String> get requires => const {'booking_catalog'};

  @override
  void mount() {
    for (final p in parts) {
      p.mount(_wiring);
    }
  }

  /// The bookings group's per-user data (same set as main.dart's group, plus
  /// the flow and rating sign-in hooks).
  @override
  void loadFor(String uid) {
    for (final p in parts) {
      p.loadFor(_wiring, uid);
    }
  }

  @override
  String? get entryFeatureId => 'booking_catalog';

  @override
  void ensureEntryLoaded() => ensureCatalogLoaded();

  /// The catalog loads when its entry route opens without content.
  void ensureCatalogLoaded() {
    for (final p in parts) {
      p.ensureEntryLoaded(_wiring);
    }
  }
}
