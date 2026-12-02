import 'package:feature_booking_rating/feature_booking_rating.dart';

import '../bookings_part.dart';

/// Tells the rating feature who signed in.
final class BookingsRatingPart extends BookingsPart {
  const BookingsRatingPart();

  @override
  void loadFor(BookingsWiring w, String uid) {
    w.feature<BookingRatingFeature>()?.onUserSignedIn(uid);
  }
}
