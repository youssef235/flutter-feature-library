import 'package:feature_booking_catalog/feature_booking_catalog.dart';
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
    // Closing the rating without a booking under it (a link straight to the
    // screen) lands on the catalog instead of leaving the customer stuck.
    w.eventBus.on<BookingReviewSkipped>().listen((_) {
      final navigator = w.navigator();
      if (navigator == null) return;
      if (navigator.canPop()) {
        navigator.pop();
      } else {
        navigator.pushReplacementNamed(BookingCatalogFeature.homeRoute);
      }
    });
  }
}
