import 'package:app_core/app_core.dart';

import '../../domain/entities/booking_home.dart';
import '../../domain/entities/booking_service_detail.dart';
import '../../domain/entities/booking_specialist.dart';
import '../../domain/entities/booking_venue_detail.dart';
import '../../domain/repositories/booking_catalog_repository.dart';
import '../dto/booking_catalog_dto.dart';

/// Booking catalog repository against the platform backend
/// (`/api/v1/booking-catalog/**`).
final class SpringBootBookingCatalogRepository
    implements BookingCatalogRepository {
  const SpringBootBookingCatalogRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  BookingCatalogException _failure(ApiException e) => BookingCatalogException(
    e.statusCode == 404 ? 'not_found' : 'server',
    e.message,
  );

  @override
  Future<BookingHome> home() async {
    try {
      final json = await _apiClient.getJson('booking-catalog/home');
      return BookingHomeDto.fromJson(json).home;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<BookingServiceDetail> serviceDetail(String serviceId) async {
    try {
      final json = await _apiClient.getJson(
        'booking-catalog/services/$serviceId',
      );
      return BookingServiceDto.fromJson(json).detail;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<BookingSpecialist> specialist(String specialistId) async {
    try {
      final json = await _apiClient.getJson(
        'booking-catalog/specialists/$specialistId',
      );
      return BookingSpecialistDto.fromJson(json).specialist;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<BookingVenueDetail> venueDetail(String venueId) async {
    try {
      final json = await _apiClient.getJson(
        'booking-catalog/venues/${Uri.encodeComponent(venueId)}',
      );
      return BookingVenueDto.fromJson(json).venue;
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        throw const BookingCatalogException(
          'not_found',
          'هذا المكان غير موجود أو أُزيل.',
        );
      }
      throw _failure(e);
    }
  }
}
