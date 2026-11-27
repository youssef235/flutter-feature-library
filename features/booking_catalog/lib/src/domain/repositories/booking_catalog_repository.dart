import '../entities/booking_home.dart';
import '../entities/booking_service_detail.dart';
import '../entities/booking_specialist.dart';
import '../entities/booking_venue_detail.dart';

/// Read-only booking catalog persistence (designs b1-b3).
abstract interface class BookingCatalogRepository {
  Future<BookingHome> home();

  /// Throws [BookingCatalogException] with code not_found when the id
  /// is unknown.
  Future<BookingServiceDetail> serviceDetail(String serviceId);

  /// Throws [BookingCatalogException] with code not_found when the id
  /// is unknown.
  Future<BookingSpecialist> specialist(String specialistId);

  /// One venue with its services and specialists. Throws
  /// [BookingCatalogException] with code not_found when the id is unknown.
  Future<BookingVenueDetail> venueDetail(String venueId);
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
