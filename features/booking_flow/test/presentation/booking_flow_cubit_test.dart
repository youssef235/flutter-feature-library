import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late BookingFlowCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Future<void> start() => cubit.startFlow(
    serviceId: 'bsvc-haircut',
    packageName: 'حلاقة + ذقن',
    specialistName: 'كريم عادل',
    venueName: 'صالون إليجانس',
    durationMin: 45,
    priceEgp: 120,
  );

  test('start preselects الجمعة ٢٧ with six open slots', () async {
    await start();
    expect(cubit.state.status, BookingFlowStatus.ready);
    expect(cubit.state.selectedDateId, '2026-11-27');
    expect(cubit.selectedDateLabel, 'جمعة ٢٧ نوفمبر');
    expect(cubit.displayDepositEgp, 30);
  });

  test('closed days and booked slots refuse selection', () async {
    await start();
    cubit.selectDay('2026-11-30');
    expect(cubit.state.selectedDateId, '2026-11-27');
    cubit.selectSlot('١٠:٠٠'); // محجوز on Friday
    expect(cubit.state.selectedTimeLabel, isNull);
    cubit.selectSlot('٦:٠٠');
    expect(cubit.state.selectedTimeLabel, '٦:٠٠');
    cubit.selectDay('2026-11-28');
    expect(cubit.state.selectedTimeLabel, isNull);
  });

  test('confirm emits BookingConfirmed with the deposit', () async {
    await start();
    // The confirmation now asks for the number the venue will call.
    await cubit.loadCustomerPhone('u1');
    cubit.selectSlot('٦:٠٠');
    final confirmed = expectLater(
      eventBus.on<BookingConfirmed>(),
      emits(isA<BookingConfirmed>().having((e) => e.payNowEgp, 'payNow', 30)),
    );
    await cubit.confirm('u1');
    await confirmed;
    expect(cubit.state.status, BookingFlowStatus.confirmed);
    expect(cubit.state.confirmed!.remainingEgp, 90);
  });

  test('full payment charges everything', () async {
    await start();
    await cubit.loadCustomerPhone('u1');
    cubit.selectSlot('٦:٠٠');
    cubit.choosePayment('full');
    await cubit.confirm('u1');
    expect(cubit.state.confirmed!.payNowEgp, 120);
    expect(cubit.state.confirmed!.remainingEgp, 0);
  });

  test('deposit disabled defaults to full', () async {
    final c = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: eventBus,
      defaultPaymentChoice: 'full',
    );
    await c.startFlow(
      serviceId: 'bsvc-haircut',
      packageName: 'p',
      specialistName: 's',
      venueName: 'v',
      durationMin: 45,
      priceEgp: 120,
    );
    expect(c.state.paymentChoice, 'full');
  });

  test('unknown service surfaces a failure', () async {
    await cubit.startFlow(
      serviceId: 'nope',
      packageName: 'p',
      specialistName: 's',
      venueName: 'v',
      durationMin: 1,
      priceEgp: 1,
    );
    expect(cubit.state.status, BookingFlowStatus.failure);
  });
}
