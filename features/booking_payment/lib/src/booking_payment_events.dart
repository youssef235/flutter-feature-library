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

/// The customer asked to see the booking from the deposit screen. The host
/// owns the list; this feature only says where they want to go (rule 11).
final class BookingDepositDone extends AppEvent {
  const BookingDepositDone({required this.bookingNumber});

  final String bookingNumber;
}

/// The customer asked for the reminder settings from a paid deposit. The
/// host owns that screen; this feature only asks (rule 11).
final class BookingDepositRemindersRequested extends AppEvent {
  const BookingDepositRemindersRequested({required this.bookingNumber});

  final String bookingNumber;
}
