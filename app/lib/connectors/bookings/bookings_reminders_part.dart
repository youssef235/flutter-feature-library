import 'package:feature_booking_reminders/feature_booking_reminders.dart';

import '../bookings_part.dart';

/// Loads the reminders on sign-in.
final class BookingsRemindersPart extends BookingsPart {
  const BookingsRemindersPart();

  @override
  void loadFor(BookingsWiring w, String uid) {
    w.feature<BookingRemindersFeature>()?.loadFor(uid);
  }
}
