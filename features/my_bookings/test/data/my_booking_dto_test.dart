import 'package:feature_my_bookings/src/data/dto/my_booking_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> json(String status) => {
        'id': 'bk1',
        'number': 'BK-1024',
        'serviceName': 'حلاقة',
        'specialistName': 'كريم',
        'venueName': 'إليجانس',
        'dateLabel': 'الجمعة ٢٧ نوفمبر',
        'timeLabel': '٦:٠٠',
        'period': 'night',
        'payNowEgp': 30,
        'remainingEgp': 90,
        'address': '١٢ ش التحرير',
        'status': status,
      };

  test('maps the backend shape and the evening suffix', () {
    final b = MyBookingDto.fromJson(json('confirmed')).booking;
    expect(b.whenLabel, 'الجمعة ٢٧ نوفمبر — ٦:٠٠ م');
    expect(b.cancelable, isTrue);
    expect(b.statusLabel, 'قادم');
  });

  test('a canceled booking gets the refund note', () {
    final b = MyBookingDto.fromJson(json('canceled')).booking;
    expect(b.cancelable, isFalse);
    expect(b.note, contains('العربون'));
  });
}
