import '../entities/my_booking.dart';

abstract interface class MyBookingsRepository {
  /// All the user's bookings, newest first.
  Future<List<MyBooking>> list(String userId);

  /// Throws [MyBookingsException] not_found for unknown ids.
  Future<MyBooking> detail(String userId, String bookingId);

  /// Cancels an upcoming booking; throws not_found / not_cancelable.
  Future<MyBooking> cancel(String userId, String bookingId);
}

final class MyBookingsException implements Exception {
  const MyBookingsException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'MyBookingsException($code): $message';
}
