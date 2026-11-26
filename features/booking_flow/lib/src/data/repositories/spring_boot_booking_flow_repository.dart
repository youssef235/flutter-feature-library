import 'package:app_core/app_core.dart';

import '../../domain/entities/booking_availability.dart';
import '../../domain/entities/confirmed_booking.dart';
import '../../domain/repositories/booking_flow_repository.dart';
import '../dto/booking_flow_dto.dart';

/// Booking flow repository against the platform backend
/// (`/api/v1/bookings/**`).
final class SpringBootBookingFlowRepository
    implements BookingFlowRepository {
  const SpringBootBookingFlowRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  BookingFlowException _failure(ApiException e) => BookingFlowException(
      switch (e.statusCode) {
        404 => 'not_found',
        409 => 'slot_taken',
        _ => 'server',
      },
      e.message);

  @override
  Future<BookingAvailability> availability(String serviceId) async {
    try {
      final json =
          await _apiClient.getJson('bookings/availability/$serviceId');
      return BookingAvailabilityDto.fromJson(json).availability;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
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
  }) async {
    try {
      final json = await _apiClient.postJson('bookings/$userId',
          body: ConfirmedBookingDto.requestJson(
              serviceId: serviceId,
              packageName: packageName,
              specialistName: specialistName,
              venueName: venueName,
              dateId: dateId,
              dateLabel: dateLabel,
              timeLabel: timeLabel,
              durationMin: durationMin,
              priceEgp: priceEgp,
              paymentChoice: paymentChoice));
      return ConfirmedBookingDto.fromJson(json).booking;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
