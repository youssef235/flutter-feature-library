import 'package:feature_booking_catalog/feature_booking_catalog.dart';

import '../bookings_part.dart';

/// The catalog's entry route loads when it opens without content, and the
/// avatar opens the profile when the profile feature is composed.
final class BookingsCatalogPart extends BookingsPart {
  const BookingsCatalogPart();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingNavRequested>().listen((event) {
      // The profile is optional: without it the avatar has nowhere to go
      // and the tap does nothing (never a crash on an unknown route).
      if (event.destination == BookingNavDestination.profile &&
          w.features.any((f) => f.id == 'profile')) {
        w.navigator()?.pushNamed('/profile');
      }
    });
  }

  @override
  void ensureEntryLoaded(BookingsWiring w) {
    final catalog = w.feature<BookingCatalogFeature>();
    if (catalog == null) return;
    if (catalog.cubit.state.status != BookingCatalogStatus.ready) {
      catalog.load();
    }
  }
}
