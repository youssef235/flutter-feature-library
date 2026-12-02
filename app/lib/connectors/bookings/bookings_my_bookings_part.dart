import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Loads حجوزاتي on sign-in.
final class BookingsMyBookingsPart extends BookingsPart {
  const BookingsMyBookingsPart();

  @override
  void loadFor(BookingsWiring w, String uid) {
    w.feature<MyBookingsFeature>()?.loadFor(uid);
  }
}
