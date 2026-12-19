import 'package:app_core/app_core.dart';

/// The gateway's payment page to open (browser or web view).
final class BookingDepositCheckoutRequested extends AppEvent {
  const BookingDepositCheckoutRequested(this.checkoutUrl, this.intentId);

  final String checkoutUrl;
  final String intentId;
}

/// The deposit was read back as PAID. The host marks the booking paid; this
/// feature never writes the booking itself (rule 11).
final class BookingDepositPaid extends AppEvent {
  const BookingDepositPaid({
    required this.bookingNumber,
    required this.amountMinor,
    required this.intentId,
  });

  final String bookingNumber;
  final int amountMinor;
  final String intentId;
}
