import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the last call and throws the configured failure.
class _FakeApi implements ApiClient {
  ApiException? failure;
  String? lastPath;
  String? lastMethod;
  Object? lastBody;

  Future<Map<String, dynamic>> _record(String m, String p, Object? b) async {
    lastMethod = m;
    lastPath = p;
    lastBody = b;
    final f = failure;
    if (f != null) throw f;
    return const {};
  }

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => _record('PATCH', path, body);

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) => _record('POST', path, body);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SpringBootBookingFlowRepository', () {
    late _FakeApi api;
    late SpringBootBookingFlowRepository repo;
    setUp(() {
      api = _FakeApi();
      repo = SpringBootBookingFlowRepository(apiClient: api);
    });

    Future<BookingFlowException> rescheduleFailure() async {
      try {
        await repo.reschedule(
          'u1',
          bookingId: 'b1',
          dateId: '2026-11-28',
          dateLabel: 'سبت ٢٨ نوفمبر',
          timeLabel: '٦:٠٠',
        );
      } on BookingFlowException catch (e) {
        return e;
      }
      fail('expected a BookingFlowException');
    }

    test('reschedule PATCHes bookings/{user}/{id} with the slot', () async {
      await repo.reschedule(
        'u1',
        bookingId: 'b1',
        dateId: '2026-11-28',
        dateLabel: 'سبت ٢٨ نوفمبر',
        timeLabel: '٦:٠٠',
      );
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, 'bookings/u1/b1');
      expect(api.lastBody, {
        'dateId': '2026-11-28',
        'dateLabel': 'سبت ٢٨ نوفمبر',
        'timeLabel': '٦:٠٠',
      });
    });

    test('maps each backend code to an Arabic message', () async {
      final expected = {
        'SLOT_TAKEN': ('slot_taken', 'حُجز'),
        'DAY_CLOSED': ('day_closed', 'إجازة'),
        'NOT_RESCHEDULABLE': ('not_reschedulable', 'لا يمكن تأجيل'),
        'PACKAGE_NOT_FOUND': ('package_not_found', 'الباقة'),
      };
      for (final entry in expected.entries) {
        api.failure = ApiException(
          'english message',
          statusCode: entry.key == 'PACKAGE_NOT_FOUND' ? 404 : 409,
          code: entry.key,
        );
        final e = await rescheduleFailure();
        expect(e.code, entry.value.$1, reason: entry.key);
        expect(e.message, contains(entry.value.$2), reason: entry.key);
        expect(e.message, isNot(contains('english')));
      }
    });

    test('403 and 401 get their own Arabic messages', () async {
      api.failure = const ApiException('x', statusCode: 403);
      expect((await rescheduleFailure()).code, 'forbidden');
      api.failure = const ApiException('x', statusCode: 401);
      expect((await rescheduleFailure()).code, 'unauthorized');
    });

    test(
      'confirm shows the Arabic package error on PACKAGE_NOT_FOUND',
      () async {
        api.failure = const ApiException(
          'x',
          statusCode: 404,
          code: 'PACKAGE_NOT_FOUND',
        );
        expect(
          () => repo.confirm(
            'u1',
            serviceId: 's',
            packageName: 'مش موجودة',
            specialistName: 'x',
            venueName: 'v',
            dateId: 'd',
            dateLabel: 'l',
            timeLabel: 't',
            durationMin: 45,
            priceEgp: 100,
            paymentChoice: 'deposit',
          ),
          throwsA(
            isA<BookingFlowException>().having(
              (e) => e.code,
              'code',
              'package_not_found',
            ),
          ),
        );
      },
    );
  });

  group('cubit reschedule mode', () {
    late EventBus bus;
    late BookingFlowCubit cubit;
    setUp(() {
      bus = EventBus();
      cubit = BookingFlowCubit(
        repository: FakeBookingFlowRepository(),
        eventBus: bus,
      );
    });
    tearDown(() async {
      await cubit.close();
      bus.dispose();
    });

    Future<void> start() => cubit.startReschedule(
      bookingId: 'b1',
      serviceId: 'bsvc-haircut',
      packageName: 'حلاقة + ذقن',
      specialistName: 'كريم عادل',
      venueName: 'صالون إليجانس',
      durationMin: 45,
      priceEgp: 120,
    );

    test('reschedule moves the booking and emits BookingRescheduled', () async {
      final events = <BookingRescheduled>[];
      bus.on<BookingRescheduled>().listen(events.add);
      await start();
      expect(cubit.state.isReschedule, isTrue);
      cubit.selectSlot('٦:٠٠');
      await cubit.reschedule('u1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, BookingFlowStatus.rescheduled);
      expect(events.single.bookingId, 'b1');
      expect(events.single.timeLabel, '٦:٠٠');
    });

    test('startFlow after a reschedule is a normal booking again', () async {
      await start();
      await cubit.startFlow(
        serviceId: 'bsvc-haircut',
        packageName: 'حلاقة + ذقن',
        specialistName: 'كريم عادل',
        venueName: 'صالون إليجانس',
        durationMin: 45,
        priceEgp: 120,
      );
      expect(cubit.state.isReschedule, isFalse);
    });
  });
}
