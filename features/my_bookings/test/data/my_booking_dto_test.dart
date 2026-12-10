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
    // The same words the booking flow's confirm screen uses, so one booking
    // never reads two different times across the app.
    expect(b.whenLabel, 'الجمعة ٢٧ نوفمبر — ٦:٠٠ مساءً');
    expect(b.cancelable, isTrue);
    expect(b.statusLabel, 'مؤكد');
  });

  test('a morning booking reads صباحًا, never مساءً', () {
    final b = MyBookingDto.fromJson({...json('confirmed'), 'period': 'morning'})
        .booking;
    expect(b.whenLabel, 'الجمعة ٢٧ نوفمبر — ٦:٠٠ صباحًا');
  });

  test('the customer the server joins in is read, and nulls read empty', () {
    final named = MyBookingDto.fromJson({
      ...json('confirmed'),
      'customer': {'name': 'محمد سيد', 'phone': '01012345678'},
    }).booking;
    expect(named.customerName, 'محمد سيد');
    expect(named.customerPhone, '01012345678');

    // No block at all, and a block whose fields are null: both read empty so
    // the screen draws a dash instead of a blank or an id.
    final absent = MyBookingDto.fromJson(json('confirmed')).booking;
    expect(absent.customerName, '');
    expect(absent.customerPhone, '');
    final nulls = MyBookingDto.fromJson({
      ...json('confirmed'),
      'customer': {'name': null, 'phone': null},
    }).booking;
    expect(nulls.customerName, '');
    expect(nulls.customerPhone, '');
  });

  test(
    'a canceled booking gets a plain cancellation note with no refund claim',
    () {
      final b = MyBookingDto.fromJson(json('canceled')).booking;
      expect(b.cancelable, isFalse);
      expect(b.note, 'تم إلغاء الحجز');
    },
  );
}
