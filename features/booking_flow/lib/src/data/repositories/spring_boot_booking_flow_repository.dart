import 'package:flutter/foundation.dart' show debugPrint;
import 'package:app_core/app_core.dart';

import '../../booking_flow_strings.dart';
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
        return BookingFlowException(
          'slot_taken',
          BookingFlowStrings.forAppLanguage.slotTaken,
        );
      case 'DAY_CLOSED':
        return BookingFlowException(
          'day_closed',
          BookingFlowStrings.forAppLanguage.dayOff,
        );
      case 'NOT_RESCHEDULABLE':
        return BookingFlowException(
          'not_reschedulable',
          BookingFlowStrings.forAppLanguage.cannotReschedule,
        );
      case 'PACKAGE_NOT_FOUND':
        return BookingFlowException(
          'package_not_found',
          BookingFlowStrings.forAppLanguage.packageGone,
        );
    }
    return switch (e.statusCode) {
      401 => BookingFlowException(
        'unauthorized',
        BookingFlowStrings.forAppLanguage.signInAgain,
      ),
      403 => BookingFlowException(
        'forbidden',
        BookingFlowStrings.forAppLanguage.notYourBooking,
      ),
      404 => BookingFlowException('not_found', e.message),
      409 => BookingFlowException(
        'slot_taken',
        BookingFlowStrings.forAppLanguage.slotTaken,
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
  Future<String?> customerPhone(String userId) async {
    try {
      final json = await _apiClient.getJson(
        'profiles/${Uri.encodeComponent(userId)}',
      );
      final raw = json['phone'];
      final phone = raw is String ? raw.trim() : '';
      return phone.isEmpty ? null : phone;
    } on ApiException {
      // A profile read must never block the flow: the field stays empty and
      // the customer types the number.
      debugPrint(
        '[booking] the profile phone could not be read; the customer types it',
      );
      return null;
    }
  }

  @override
  Future<void> saveCustomerPhone(String userId, String phone) async {
    try {
      // The profile endpoint writes the whole editable set, so the name the
      // account already holds rides along untouched.
      final current = await _apiClient.getJson(
        'profiles/${Uri.encodeComponent(userId)}',
      );
      final name = '${current['displayName'] ?? ''}'.trim();
      if (name.isEmpty) {
        // The server refuses a write with no name; the booking still goes
        // through rather than stranding the customer on a profile problem.
        debugPrint(
          '[booking] the profile holds no name; the phone was not saved',
        );
        return;
      }
      await _apiClient.putJson(
        'profiles/${Uri.encodeComponent(userId)}',
        body: {'displayName': name, 'phone': phone},
      );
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
