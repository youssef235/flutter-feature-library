import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Joins حجوزاتي and the rating: قيّم on a past booking opens the rating
/// screen for that booking.
final class BookingsRateLink extends BookingsPart {
  const BookingsRateLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<MyBookingRateRequested>().listen((event) {
      w.feature<BookingRatingFeature>()?.startReview(
        ReviewTarget(
          bookingId: event.bookingId,
          title: event.title,
          subtitle: event.subtitle,
        ),
      );
      w.navigator()?.pushNamed(BookingRatingFeature.homeRoute);
    });
  }
}
