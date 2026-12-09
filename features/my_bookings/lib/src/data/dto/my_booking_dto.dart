import '../../domain/entities/my_booking.dart';

/// camelCase mirror of the backend BookingResponse.
final class MyBookingDto {
  const MyBookingDto({required this.booking});

  final MyBooking booking;

  factory MyBookingDto.fromJson(Map<String, dynamic> json) {
    final period = json['period'] as String;
    // The same words the booking flow uses, so one booking never reads two
    // different times across the app.
    final suffix = period == 'morning' ? 'صباحًا' : 'مساءً';
    final status = json['status'] as String;
    return MyBookingDto(
      booking: MyBooking(
        id: json['id'] as String,
        number: json['number'] as String,
        serviceName: json['serviceName'] as String,
        specialistName: json['specialistName'] as String,
        venueName: json['venueName'] as String,
        whenLabel: '${json['dateLabel']} — ${json['timeLabel']} $suffix',
        status: status,
        payNowEgp: (json['payNowEgp'] as num).toInt(),
        remainingEgp: (json['remainingEgp'] as num).toInt(),
        serviceId: json['serviceId'] as String? ?? '',
        durationMin: (json['durationMin'] as num?)?.toInt() ?? 0,
        reviewed: json['reviewed'] as bool? ?? false,
        address: json['address'] as String? ?? '',
        note: status == 'canceled' ? 'تم إلغاء الحجز' : null,
      ),
    );
  }
}
