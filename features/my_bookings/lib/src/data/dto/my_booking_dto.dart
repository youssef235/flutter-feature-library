import '../../my_bookings_strings.dart';

import '../../domain/entities/my_booking.dart';

/// camelCase mirror of the backend BookingResponse.
final class MyBookingDto {
  const MyBookingDto({required this.booking});

  final MyBooking booking;

  factory MyBookingDto.fromJson(Map<String, dynamic> json) {
    final period = json['period'] as String;
    // The same words the booking flow uses, so one booking never reads two
    // different times across the app. The server's own `periodLabel` wins
    // when it sends one: it knows a noon slot is «ظهرًا», not «صباحًا».
    final periodLabel = (json['periodLabel'] as String? ?? '').trim();
    final suffix = periodLabel.isNotEmpty
        ? periodLabel
        : (period == 'morning'
              ? MyBookingsStrings.forAppLanguage.morning
              : MyBookingsStrings.forAppLanguage.evening);
    final status = json['status'] as String;
    // The customer the booking belongs to, joined by the server. A missing
    // block or a null field reads as empty, never as the account id.
    final customer = switch (json['customer']) {
      Map<String, dynamic> m => m,
      _ => const <String, dynamic>{},
    };
    String customerField(String key) => switch (customer[key]) {
      String v => v.trim(),
      _ => '',
    };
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
        note: status == 'canceled'
            ? MyBookingsStrings.forAppLanguage.canceledNote
            : null,
        customerName: customerField('name'),
        customerPhone: customerField('phone'),
        startsAt: DateTime.tryParse(json['startsAt'] as String? ?? ''),
      ),
    );
  }
}
