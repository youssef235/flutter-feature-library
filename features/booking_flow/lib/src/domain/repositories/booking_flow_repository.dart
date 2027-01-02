import '../entities/booking_availability.dart';
import '../entities/booking_settings.dart';
import '../entities/confirmed_booking.dart';

/// Booking flow persistence: availability plus confirmation
/// (designs b4-b6).
abstract interface class BookingFlowRepository {
  /// Throws [BookingFlowException] with code not_found when the service
  /// is unknown.
  Future<BookingAvailability> availability(String serviceId);

  /// The owner's payment settings; falls back to the defaults when the
  /// server does not send them.
  Future<BookingSettings> settings();

  /// The mobile number the account already holds, or null when its profile
  /// carries none. The confirmation screen starts filled in from here.
  Future<String?> customerPhone(String userId);

  /// Stores the number the customer typed on the confirmation screen in the
  /// account's profile, so the venue can reach them and the next booking is
  /// already filled in.
  Future<void> saveCustomerPhone(String userId, String phone);

  /// Confirms the booking; the deposit payment is a recorded choice
  /// only (stub). Throws [BookingFlowException] on taken slots (409)
  /// or unknown days/slots (404).
  Future<ConfirmedBooking> confirm(
    String userId, {
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
    required int durationMin,
    required int priceEgp,
    required String paymentChoice,
    String? startsAt,
  });

  /// Moves an existing booking to a new slot (PATCH). Throws
  /// [BookingFlowException] slot_taken / day_closed / not_reschedulable /
  /// not_found / forbidden.
  Future<void> reschedule(
    String userId, {
    required String bookingId,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
  });
}

/// Domain failure for the booking flow feature; [message] is
/// user-presentable.
final class BookingFlowException implements Exception {
  const BookingFlowException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'BookingFlowException($code): $message';
}
