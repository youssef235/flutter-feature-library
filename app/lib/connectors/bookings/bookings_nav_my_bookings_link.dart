import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Joins the catalog's tab bar and حجوزاتي.
final class BookingsNavMyBookingsLink extends BookingsPart {
  const BookingsNavMyBookingsLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingNavRequested>().listen((event) {
      if (event.destination == BookingNavDestination.myBookings) {
        w.navigator()?.pushNamed(MyBookingsFeature.homeRoute);
      }
    });
  }
}
