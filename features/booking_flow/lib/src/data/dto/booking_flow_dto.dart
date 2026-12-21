import '../../domain/entities/booking_availability.dart';
import '../../domain/entities/confirmed_booking.dart';

/// The availability payload (designs b4-b5): camelCase keys, mirrored
/// field-for-field with the backend BookingAvailabilityResponse.
final class BookingAvailabilityDto {
  const BookingAvailabilityDto({required this.availability});

  final BookingAvailability availability;

  factory BookingAvailabilityDto.fromJson(Map<String, dynamic> json) {
    return BookingAvailabilityDto(
      availability: BookingAvailability(
        serviceId: json['serviceId'] as String,
        monthLabel: json['monthLabel'] as String,
        weekdays: (json['weekdays'] as List<dynamic>? ?? const [])
            .map((e) => e as String)
            .toList(growable: false),
        days: (json['days'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return BookingDay(
                dateId: m['dateId'] as String,
                weekdayLabel: m['weekdayLabel'] as String,
                dayNum: m['dayNum'] as String,
                closed: m['closed'] as bool,
                availableCount: (m['availableCount'] as num).toInt(),
                slots: (m['slots'] as List<dynamic>? ?? const [])
                    .map((s) {
                      final sm = s as Map<String, dynamic>;
                      return BookingSlot(
                        timeLabel: sm['timeLabel'] as String,
                        period: sm['period'] as String,
                        periodLabel: (sm['periodLabel'] as String?) ?? '',
                        available: sm['available'] as bool,
                      );
                    })
                    .toList(growable: false),
              );
            })
            .toList(growable: false),
        closedNote: json['closedNote'] as String,
      ),
    );
  }
}

/// The confirmation response payload (design b6).
final class ConfirmedBookingDto {
  const ConfirmedBookingDto({required this.booking});

  final ConfirmedBooking booking;

  factory ConfirmedBookingDto.fromJson(Map<String, dynamic> json) {
    return ConfirmedBookingDto(
      booking: ConfirmedBooking(
        id: json['id'] as String,
        serviceId: json['serviceId'] as String,
        serviceName: json['serviceName'] as String,
        specialistName: json['specialistName'] as String,
        venueName: json['venueName'] as String,
        dateId: json['dateId'] as String,
        dateLabel: json['dateLabel'] as String,
        timeLabel: json['timeLabel'] as String,
        period: json['period'] as String,
        periodLabel: (json['periodLabel'] as String?) ?? '',
        durationMin: (json['durationMin'] as num).toInt(),
        priceEgp: (json['priceEgp'] as num).toInt(),
        paymentChoice: json['paymentChoice'] as String,
        payNowEgp: (json['payNowEgp'] as num).toInt(),
        remainingEgp: (json['remainingEgp'] as num).toInt(),
        status: json['status'] as String,
        startsAt: DateTime.tryParse(json['startsAt'] as String? ?? ''),
      ),
    );
  }

  /// The request body for POST /api/v1/bookings/{userId}.
  static Map<String, dynamic> requestJson({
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
  }) => {
    'serviceId': serviceId,
    'packageName': packageName,
    'specialistName': specialistName,
    'venueName': venueName,
    'dateId': dateId,
    'dateLabel': dateLabel,
    'timeLabel': timeLabel,
    'durationMin': durationMin,
    'priceEgp': priceEgp,
    'paymentChoice': paymentChoice,
    // Absent when the slot's time could not be read exactly: the booking is
    // saved and simply gets no reminders.
    if (startsAt != null) 'startsAt': startsAt,
  };
}
