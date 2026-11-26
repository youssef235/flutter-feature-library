import 'package:feature_booking_flow/src/data/dto/booking_flow_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('availability dto mirrors the backend camelCase shape', () {
    final dto = BookingAvailabilityDto.fromJson({
      'serviceId': 'bsvc-haircut',
      'monthLabel': 'نوفمبر ٢٠٢٦',
      'weekdays': ['أحد'],
      'closedNote': 'مقفول',
      'days': [
        {
          'dateId': '2026-11-27',
          'weekdayLabel': 'جمعة',
          'dayNum': '٢٧',
          'closed': false,
          'availableCount': 1,
          'slots': [
            {'timeLabel': '٦:٠٠', 'period': 'night', 'available': true}
          ],
        }
      ],
    });
    expect(dto.availability.days.single.slots.single.timeLabel, '٦:٠٠');
    expect(dto.availability.days.single.availableCount, 1);
  });

  test('confirmed dto parses and request json carries every field', () {
    final dto = ConfirmedBookingDto.fromJson({
      'id': 'bk1',
      'serviceId': 's',
      'serviceName': 'حلاقة',
      'specialistName': 'كريم',
      'venueName': 'إليجانس',
      'dateId': '2026-11-27',
      'dateLabel': 'الجمعة ٢٧ نوفمبر',
      'timeLabel': '٦:٠٠',
      'period': 'night',
      'durationMin': 45,
      'priceEgp': 120,
      'paymentChoice': 'deposit',
      'payNowEgp': 30,
      'remainingEgp': 90,
      'status': 'confirmed',
    });
    expect(dto.booking.payNowEgp, 30);
    final body = ConfirmedBookingDto.requestJson(
        serviceId: 's',
        packageName: 'p',
        specialistName: 'k',
        venueName: 'v',
        dateId: 'd',
        dateLabel: 'dl',
        timeLabel: 't',
        durationMin: 45,
        priceEgp: 120,
        paymentChoice: 'full');
    expect(body.keys, hasLength(10));
  });
}
