import 'package:feature_booking_branches/feature_booking_branches.dart';

import '../bookings_part.dart';

/// Loads the branches on sign-in.
final class BookingsBranchesPart extends BookingsPart {
  const BookingsBranchesPart();

  @override
  void loadFor(BookingsWiring w, String uid) {
    w.feature<BookingBranchesFeature>()?.load();
  }
}
