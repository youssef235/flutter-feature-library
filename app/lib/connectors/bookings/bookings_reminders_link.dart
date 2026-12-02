import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Joins حجوزاتي and the reminders: the loaded upcoming bookings feed the
/// reminders screen.
final class BookingsRemindersLink extends BookingsPart {
  const BookingsRemindersLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<MyBookingsLoaded>().listen((event) {
      w.feature<BookingRemindersFeature>()?.cubit.setUpcoming([
        for (final u in event.upcoming)
          UpcomingReminder(title: u.title, whenLabel: u.whenLabel),
      ]);
    });
  }
}
