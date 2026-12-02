import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_search/feature_booking_search.dart';

import '../bookings_part.dart';

/// Joins the catalog's search control and the search screen.
final class BookingsNavSearchLink extends BookingsPart {
  const BookingsNavSearchLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingNavRequested>().listen((event) {
      if (event.destination == BookingNavDestination.search) {
        w.navigator()?.pushNamed(BookingSearchFeature.homeRoute);
      }
    });
  }
}
