import '../../my_bookings_strings.dart';

import 'package:app_core/app_core.dart';

import '../../domain/entities/my_booking.dart';
import '../../domain/repositories/my_bookings_repository.dart';
import '../dto/my_booking_dto.dart';

/// My bookings against the platform backend (`/api/v1/bookings/**`).
final class SpringBootMyBookingsRepository implements MyBookingsRepository {
  const SpringBootMyBookingsRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  /// Backend machine codes first (NOT_CANCELABLE, BOOKING_NOT_FOUND), then
  /// the HTTP status; messages are Arabic, never the raw server text.
  MyBookingsException _failure(ApiException e) {
    if (e.code == 'NOT_CANCELABLE' || e.statusCode == 409) {
      return MyBookingsException(
        'not_cancelable',
        MyBookingsStrings.forAppLanguage.cannotCancel,
      );
    }
    if (e.code == 'BOOKING_NOT_FOUND' || e.statusCode == 404) {
      return MyBookingsException(
        'not_found',
        MyBookingsStrings.forAppLanguage.notFound,
      );
    }
    if (e.statusCode == 401) {
      return MyBookingsException(
        'unauthorized',
        MyBookingsStrings.forAppLanguage.signInAgain,
      );
    }
    return MyBookingsException('server', e.message);
  }

  @override
  Future<List<MyBooking>> list(String userId) async {
    try {
      final json = await _apiClient.getJson('bookings/$userId');
      return (json['bookings'] as List<dynamic>? ?? const [])
          .map((e) => MyBookingDto.fromJson(e as Map<String, dynamic>).booking)
          .toList(growable: false);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<MyBooking> detail(String userId, String bookingId) async {
    try {
      final json = await _apiClient.getJson('bookings/$userId/$bookingId');
      return MyBookingDto.fromJson(json).booking;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<MyBooking> cancel(String userId, String bookingId) async {
    try {
      final json = await _apiClient.postJson(
        'bookings/$userId/$bookingId/cancel',
        body: const {},
      );
      return MyBookingDto.fromJson(json).booking;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
