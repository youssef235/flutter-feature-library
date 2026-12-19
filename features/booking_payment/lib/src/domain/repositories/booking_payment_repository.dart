import '../entities/deposit_intent.dart';

/// The deposit side of a booking: one intent, then reads of its state.
abstract interface class BookingPaymentRepository {
  /// Creates the deposit intent for [bookingNumber]. No amount is sent: the
  /// server takes it from the booking it already confirmed, so a client can
  /// never decide what to charge.
  Future<DepositIntent> createDepositIntent(
    String userId, {
    required String bookingNumber,
  });

  /// The only source of truth for an intent's outcome.
  Future<DepositIntent> intent(String userId, String intentId);
}

/// Domain failure for the deposit feature; [message] is user-presentable.
final class BookingPaymentException implements Exception {
  const BookingPaymentException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'BookingPaymentException($code): $message';
}
