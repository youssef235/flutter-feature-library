import '../entities/booking_home.dart';
import '../entities/booking_service_detail.dart';
import '../entities/booking_specialist.dart';

/// Read-only booking catalog persistence (designs b1-b3).
abstract interface class BookingCatalogRepository {
  Future<BookingHome> home();

  /// Throws [BookingCatalogException] with code not_found when the id
  /// is unknown.
  Future<BookingServiceDetail> serviceDetail(String serviceId);

  /// Throws [BookingCatalogException] with code not_found when the id
  /// is unknown.
  Future<BookingSpecialist> specialist(String specialistId);
}

/// Domain failure for the booking catalog feature; [message] is
/// user-presentable.
final class BookingCatalogException implements Exception {
  const BookingCatalogException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'BookingCatalogException($code): $message';
}
