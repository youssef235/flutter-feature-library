import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Joins حجوزاتي, the deposit and the reminders: the loaded upcoming bookings
/// feed the reminders screen, the list's bell and a paid deposit both open it.
final class BookingsRemindersLink extends BookingsPart {
  const BookingsRemindersLink();

  @override
  void mount(BookingsWiring w) {
    void open() {
      final reminders = w.feature<BookingRemindersFeature>();
      if (reminders == null) return;
      w.navigator()?.pushNamed(BookingRemindersFeature.homeRoute);
    }

    w.eventBus.on<MyBookingsLoaded>().listen((event) {
      w.feature<BookingRemindersFeature>()?.cubit.setUpcoming([
        for (final u in event.upcoming)
          UpcomingReminder(title: u.title, whenLabel: u.whenLabel),
      ]);
    });

    // حجوزاتي draws the bell only because a host offered it.
    w.feature<MyBookingsFeature>()?.onReminders = open;
    w.eventBus.on<BookingDepositRemindersRequested>().listen((_) => open());
  }
}
