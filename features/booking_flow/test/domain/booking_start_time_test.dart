import 'package:feature_booking_flow/src/data/dto/booking_flow_dto.dart';
import 'package:feature_booking_flow/src/domain/booking_start_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('bookingStartsAt', () {
    test('reads an afternoon label marked م', () {
      final start = bookingStartsAt(dateId: '2026-12-22', timeLabel: '٥:٣٠ م');
      expect(start, isNotNull);
      expect(start!.year, 2026);
      expect(start.month, 12);
      expect(start.day, 22);
      expect(start.hour, 17);
      expect(start.minute, 30);
    });

    test('reads a morning label marked ص', () {
      final start = bookingStartsAt(dateId: '2026-12-22', timeLabel: '١٠:٠٠ ص');
      expect(start!.hour, 10);
    });

    test('falls back to the slot period when the label has no marker', () {
      expect(
        bookingStartsAt(
          dateId: '2026-12-22',
          timeLabel: '٤:٠٠',
          period: 'night',
        )!.hour,
        16,
      );
      expect(
        bookingStartsAt(
          dateId: '2026-12-22',
          timeLabel: '٤:٠٠',
          period: 'morning',
        )!.hour,
        4,
      );
    });

    test('returns null rather than guess an unmarked hour', () {
      expect(bookingStartsAt(dateId: '2026-12-22', timeLabel: '٤:٠٠'), isNull);
    });

    test('reads ١٢ ص as noon and refuses ١٢ م as ambiguous', () {
      expect(
        bookingStartsAt(
          dateId: '2026-12-22',
          timeLabel: '١٢:٠٠',
          period: 'morning',
        )!.hour,
        12,
      );
      expect(bookingStartsAt(dateId: '2026-12-22', timeLabel: '١٢:٠٠ م'), isNull);
    });

    test('reads a Latin marker before the slot period', () {
      // A night slot labelled «4:00 AM» is four in the morning; the period
      // must not win over the label's own marker.
      expect(
        bookingStartsAt(
          dateId: '2026-12-22',
          timeLabel: '4:00 AM',
          period: 'night',
        )!.hour,
        4,
      );
      expect(
        bookingStartsAt(
          dateId: '2026-12-22',
          timeLabel: '4:00 PM',
          period: 'morning',
        )!.hour,
        16,
      );
    });

    test('reads a Latin noon as noon, and leaves the Arabic one alone', () {
      // «12 PM» is not ambiguous the way «١٢ م» is: it is noon, the instant
      // «١٢ ص» names.
      expect(
        bookingStartsAt(dateId: '2026-12-22', timeLabel: '12:00 PM')!.hour,
        12,
      );
      expect(bookingStartsAt(dateId: '2026-12-22', timeLabel: '١٢:٠٠ م'), isNull);
      expect(
        bookingStartsAt(dateId: '2026-12-22', timeLabel: '١٢:٠٠ ص')!.hour,
        12,
      );
      // The Arabic labels keep their own reading.
      expect(
        bookingStartsAt(dateId: '2026-12-22', timeLabel: '٤:٠٠ م')!.hour,
        16,
      );
      expect(
        bookingStartsAt(dateId: '2026-12-22', timeLabel: '٤:٠٠ ص')!.hour,
        4,
      );
    });

    test('returns null for a date that is not yyyy-MM-dd', () {
      expect(bookingStartsAt(dateId: '٢٢ ديسمبر', timeLabel: '٥:٣٠ م'), isNull);
      expect(bookingStartsAt(dateId: '', timeLabel: '٥:٣٠ م'), isNull);
    });
  });

  group('isoWithOffset', () {
    test('always writes an offset, so the server can accept it', () {
      final iso = isoWithOffset(DateTime(2026, 12, 22, 17, 30));
      expect(
        iso,
        matches(RegExp(r'^2026-12-22T17:30:00[+-]\d{2}:\d{2}$')),
      );
    });

    test('bookingStartsAtIso composes both steps', () {
      final iso = bookingStartsAtIso(
        dateId: '2026-12-22',
        timeLabel: '٥:٣٠ م',
      );
      expect(iso, matches(RegExp(r'^2026-12-22T17:30:00[+-]\d{2}:\d{2}$')));
    });
  });

  group('ConfirmedBookingDto.requestJson', () {
    Map<String, dynamic> body({String? startsAt}) => ConfirmedBookingDto.requestJson(
      serviceId: 's1',
      packageName: 'حلاقة',
      specialistName: 'كريم',
      venueName: 'المهندسين',
      dateId: '2026-12-22',
      dateLabel: 'الثلاثاء ٢٢ ديسمبر',
      timeLabel: '٥:٣٠ م',
      durationMin: 45,
      priceEgp: 300,
      paymentChoice: 'deposit',
      startsAt: startsAt,
    );

    test('carries startsAt when the time is known', () {
      expect(body(startsAt: '2026-12-22T17:30:00+02:00')['startsAt'],
          '2026-12-22T17:30:00+02:00');
    });

    test('leaves startsAt out entirely when the time is unknown', () {
      expect(body().containsKey('startsAt'), isFalse);
    });
  });
}
