import 'package:feature_my_bookings/src/domain/entities/my_booking.dart';
import 'package:flutter_test/flutter_test.dart';

MyBooking booking({String status = 'confirmed', DateTime? startsAt}) => MyBooking(
  id: 'bk-1',
  number: 'B-1',
  serviceName: 'حلاقة',
  specialistName: 'كريم',
  venueName: 'المهندسين',
  whenLabel: 'الثلاثاء ٢٢ ديسمبر — ٥:٣٠ م',
  status: status,
  payNowEgp: 75,
  remainingEgp: 225,
  startsAt: startsAt,
);

void main() {
  test('a confirmed booking whose start has passed is no longer upcoming', () {
    final past = DateTime.now().subtract(const Duration(hours: 3));
    expect(booking(startsAt: past).tab, MyBookingsTab.past);
  });

  test('a confirmed booking in the future stays upcoming', () {
    final future = DateTime.now().add(const Duration(hours: 5));
    expect(booking(startsAt: future).tab, MyBookingsTab.upcoming);
  });

  test('a booking with no startsAt keeps the old status-only behaviour', () {
    expect(booking().tab, MyBookingsTab.upcoming);
    expect(booking(status: 'completed').tab, MyBookingsTab.past);
    expect(booking(status: 'canceled').tab, MyBookingsTab.canceled);
  });
}
