import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Joins the flow and حجوزاتي: a confirmed or moved booking refreshes the
/// list, and إعادة جدولة opens the same calendar and slot screens in
/// reschedule mode.
final class BookingsFlowMyBookingsLink extends BookingsPart {
  const BookingsFlowMyBookingsLink();

  @override
  void mount(BookingsWiring w) {
    void refresh() {
      final my = w.feature<MyBookingsFeature>();
      my?.loadFor(my.userId);
    }

    w.eventBus.on<BookingConfirmed>().listen((_) => refresh());
    w.eventBus.on<BookingRescheduled>().listen((_) => refresh());
    w.eventBus.on<MyBookingRescheduleRequested>().listen((event) {
      w.feature<BookingFlowFeature>()?.startReschedule(
        bookingId: event.bookingId,
        serviceId: event.serviceId,
        packageName: event.packageName,
        specialistName: event.specialistName,
        venueName: event.venueName,
        durationMin: event.durationMin,
        priceEgp: event.priceEgp,
      );
      w.navigator()?.pushNamed(BookingFlowFeature.homeRoute);
    });
  }
}
