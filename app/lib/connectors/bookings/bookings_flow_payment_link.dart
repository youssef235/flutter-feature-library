import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_payment/feature_booking_payment.dart';

import '../bookings_part.dart';

/// Joins the flow and the deposit: a confirmed booking that chose the
/// deposit opens the payment step with the server's own figures.
///
/// Nothing is charged here and nothing is recomputed: the numbers come from
/// the confirmation the server returned.
final class BookingsFlowPaymentLink extends BookingsPart {
  const BookingsFlowPaymentLink();

  @override
  void mount(BookingsWiring w) {
    w.eventBus.on<BookingConfirmed>().listen((event) {
      if (event.paymentChoice != 'deposit' || event.payNowEgp <= 0) return;
      final payment = w.feature<BookingPaymentFeature>();
      // The booking's own customer, not the host's session: an embedded
      // preview confirms as its sample customer with no session at all, and
      // the deposit has to belong to the same person the booking does.
      final userId = event.userId.isNotEmpty
          ? event.userId
          : w.sessionUserId();
      if (payment == null || userId == null) return;
      payment.loadFor(
        userId,
        bookingNumber: event.bookingId,
        payNowEgp: event.payNowEgp,
        remainingEgp: event.remainingEgp,
        serviceName: event.serviceName,
        specialistName: event.specialistName,
        venueName: event.venueName,
        dateLabel: event.dateLabel,
        timeLabel: event.timeLabel,
      );
      w.navigator()?.pushNamed(BookingPaymentFeature.homeRoute);
    });
  }
}
