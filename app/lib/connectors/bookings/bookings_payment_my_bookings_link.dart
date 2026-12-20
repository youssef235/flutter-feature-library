import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';

import '../bookings_part.dart';

/// Joins the deposit and حجوزاتي: once the deposit is paid (or the customer
/// asks for the list from that screen), the list is refreshed and shown, so a
/// paid booking is never a dead end.
final class BookingsPaymentMyBookingsLink extends BookingsPart {
  const BookingsPaymentMyBookingsLink();

  @override
  void mount(BookingsWiring w) {
    void open() {
      final my = w.feature<MyBookingsFeature>();
      final userId = w.sessionUserId();
      if (my == null) return;
      final id = userId ?? my.userId;
      if (id.isNotEmpty) my.loadFor(id);
      final nav = w.navigator();
      if (nav == null) return;
      if (nav.canPop()) nav.pop();
      nav.pushNamed(MyBookingsFeature.homeRoute);
    }

    w.eventBus.on<BookingDepositDone>().listen((_) => open());
    w.eventBus.on<BookingDepositPaid>().listen((_) {
      final my = w.feature<MyBookingsFeature>();
      final id = w.sessionUserId() ?? my?.userId ?? '';
      if (my != null && id.isNotEmpty) my.loadFor(id);
    });
  }
}
