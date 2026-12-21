import 'package:flutter/foundation.dart' show debugPrint;
import 'package:app_core/app_core.dart';

import '../../domain/entities/booking_availability.dart';
import '../../domain/entities/booking_settings.dart';
import '../../domain/entities/confirmed_booking.dart';
import '../../domain/repositories/booking_flow_repository.dart';
import '../dto/booking_flow_dto.dart';

/// Booking flow repository against the platform backend
/// (`/api/v1/bookings/**`).
final class SpringBootBookingFlowRepository implements BookingFlowRepository {
  const SpringBootBookingFlowRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  /// Maps the backend's machine codes (SLOT_TAKEN, DAY_CLOSED,
  /// NOT_RESCHEDULABLE, PACKAGE_NOT_FOUND) to a domain code plus a clear
  /// Arabic message; unknown failures fall back on the HTTP status.
  BookingFlowException _failure(ApiException e) {
    switch (e.code) {
      case 'SLOT_TAKEN':
        return const BookingFlowException(
          'slot_taken',
          'الميعاد ده اتحجز قبل كده. اختار ميعاد تاني.',
        );
      case 'DAY_CLOSED':
        return const BookingFlowException(
          'day_closed',
          'اليوم ده إجازة. اختار يوم تاني.',
        );
      case 'NOT_RESCHEDULABLE':
        return const BookingFlowException(
          'not_reschedulable',
          'الحجز ده مينفعش يتأجل.',
        );
      case 'PACKAGE_NOT_FOUND':
        return const BookingFlowException(
          'package_not_found',
          'الباقة دي مش موجودة. ارجع واختار الباقة تاني.',
        );
    }
    return switch (e.statusCode) {
      401 => const BookingFlowException(
        'unauthorized',
        'سجّل دخولك تاني وجرّب.',
      ),
      403 => const BookingFlowException('forbidden', 'الحجز ده مش بتاعك.'),
      404 => BookingFlowException('not_found', e.message),
      409 => const BookingFlowException(
        'slot_taken',
        'الميعاد ده اتحجز قبل كده. اختار ميعاد تاني.',
      ),
      _ => BookingFlowException('server', e.message),
    };
  }

  @override
  Future<BookingAvailability> availability(String serviceId) async {
    try {
      final json = await _apiClient.getJson('bookings/availability/$serviceId');
      return BookingAvailabilityDto.fromJson(json).availability;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<BookingSettings> settings() async {
    try {
      final json = await _apiClient.getJson('booking-catalog/home');
      final raw = json['settings'];
      return BookingSettings.fromJson(raw is Map<String, dynamic> ? raw : null);
    } on ApiException {
      // A settings read must never block the flow.
      // Settings the server did not send are not settings the app may invent:
      // a guessed deposit is a number the owner never set.
      debugPrint(
        '[booking] booking settings could not be read; '
        'the deposit option is hidden rather than guessed',
      );
      return BookingSettings.noDeposit;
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
    String? startsAt,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'bookings/$userId',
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
          paymentChoice: paymentChoice,
          startsAt: startsAt,
        ),
      );
      return ConfirmedBookingDto.fromJson(json).booking;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> reschedule(
    String userId, {
    required String bookingId,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
  }) async {
    try {
      await _apiClient.patchJson(
        'bookings/$userId/$bookingId',
        body: {
          'dateId': dateId,
          'dateLabel': dateLabel,
          'timeLabel': timeLabel,
        },
      );
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
