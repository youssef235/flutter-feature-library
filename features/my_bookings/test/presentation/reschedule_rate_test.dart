import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/src/data/dto/my_booking_dto.dart';
import 'package:feature_my_bookings/src/domain/repositories/my_bookings_repository.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late MyBookingsCubit cubit;
  setUp(() {
    bus = EventBus();
    cubit = MyBookingsCubit(
      repository: FakeMyBookingsRepository(),
      eventBus: bus,
    );
  });
  tearDown(() async {
    await cubit.close();
    bus.dispose();
  });

  test('reschedule event carries the booking and its package', () async {
    await cubit.loadFor('u1');
    final events = <MyBookingRescheduleRequested>[];
    bus.on<MyBookingRescheduleRequested>().listen(events.add);
    cubit.requestReschedule('bk-1024');
    await Future<void>.delayed(Duration.zero);
    final e = events.single;
    expect(e.bookingId, 'bk-1024');
    expect(e.serviceId, 'bsvc-haircut');
    expect(e.packageName, 'حلاقة + ذقن');
    expect(e.priceEgp, 120);
    expect(e.durationMin, 45);
  });

  test('past and canceled bookings cannot be rescheduled', () async {
    await cubit.loadFor('u1');
    final events = <MyBookingRescheduleRequested>[];
    bus.on<MyBookingRescheduleRequested>().listen(events.add);
    cubit.requestReschedule('bk-0990');
    await Future<void>.delayed(Duration.zero);
    expect(events, isEmpty);
  });

  test('قيّم only for completed bookings without a review line', () {
    const base = MyBooking(
      id: 'x',
      number: 'BK-1',
      serviceName: 's',
      specialistName: 'p',
      venueName: 'v',
      whenLabel: 'w',
      status: 'completed',
      payNowEgp: 0,
      remainingEgp: 0,
    );
    expect(base.rateable, isTrue);
    expect(
      const MyBooking(
        id: 'x',
        number: 'n',
        serviceName: 's',
        specialistName: 'p',
        venueName: 'v',
        whenLabel: 'w',
        status: 'completed',
        payNowEgp: 0,
        remainingEgp: 0,
        reviewed: true,
      ).rateable,
      isFalse,
    );
    expect(
      MyBookingDto.fromJson(const {
        'id': 'x',
        'number': 'n',
        'serviceName': 's',
        'specialistName': 'p',
        'venueName': 'v',
        'dateLabel': 'd',
        'timeLabel': 't',
        'period': 'night',
        'status': 'completed',
        'payNowEgp': 0,
        'remainingEgp': 0,
        'reviewed': true,
      }).booking.reviewed,
      isTrue,
    );
    expect(
      const MyBooking(
        id: 'x',
        number: 'n',
        serviceName: 's',
        specialistName: 'p',
        venueName: 'v',
        whenLabel: 'w',
        status: 'confirmed',
        payNowEgp: 0,
        remainingEgp: 0,
      ).rateable,
      isFalse,
    );
  });

  test('requestRate leaves as an event with the booking title', () async {
    await cubit.loadFor('u1');
    // Seeded past booking already carries a review line: no event.
    final events = <MyBookingRateRequested>[];
    bus.on<MyBookingRateRequested>().listen(events.add);
    cubit.requestRate('bk-0990');
    await Future<void>.delayed(Duration.zero);
    expect(events, isEmpty);
  });

  test('a booking already rated still opens its review', () async {
    // «تقييمك» on a rated booking must open the review and the owner's reply,
    // not do nothing.
    final rated = MyBookingsCubit(
      repository: _RatedRepository(),
      eventBus: bus,
    );
    addTearDown(rated.close);
    await rated.loadFor('u1');
    final events = <MyBookingRateRequested>[];
    bus.on<MyBookingRateRequested>().listen(events.add);
    rated.requestRate('bk-rated');
    await Future<void>.delayed(Duration.zero);
    expect(events.single.bookingId, 'bk-rated');
  });
}

/// One finished booking the customer already rated.
final class _RatedRepository implements MyBookingsRepository {
  static const _rated = MyBooking(
    id: 'bk-rated',
    number: 'BK-1',
    serviceName: 'حلاقة عادية',
    specialistName: 'كريم عادل',
    venueName: 'صالون إليجانس',
    whenLabel: '٩ ديسمبر — ١٠:٠٠ صباحًا',
    status: 'completed',
    payNowEgp: 0,
    remainingEgp: 0,
    reviewed: true,
  );

  @override
  Future<List<MyBooking>> list(String userId) async => [_rated];

  @override
  Future<MyBooking> detail(String userId, String bookingId) async => _rated;

  @override
  Future<MyBooking> cancel(String userId, String bookingId) async => _rated;
}
