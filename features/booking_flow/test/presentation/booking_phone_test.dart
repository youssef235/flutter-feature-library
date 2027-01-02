import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A clinic cannot call a customer it has no number for: the confirmation
/// screen asks for one, keeps it in the account, and refuses to book without
/// it. Before this, nothing in the flow mentioned a phone at all and the
/// booking went through, leaving «التليفون: —» on the venue's side.
Future<BookingFlowCubit> _ready(FakeBookingFlowRepository repository) async {
  final cubit = BookingFlowCubit(
    repository: repository,
    eventBus: EventBus(),
    defaultPaymentChoice: 'onsite',
  );
  await cubit.startFlow(
    serviceId: 'bsvc-dental-checkup',
    packageName: 'كشف أسنان',
    specialistName: 'د. مريم سعيد',
    venueName: 'عيادة سمايل كير',
    durationMin: 20,
    priceEgp: 300,
  );
  final day = cubit.state.availability!.days.firstWhere((d) => !d.closed);
  final slot = day.slots.firstWhere((s) => s.available);
  cubit.selectDay(day.dateId);
  cubit.selectSlot(slot.timeLabel);
  return cubit;
}

void main() {
  test('a booking with no phone is refused, not confirmed', () async {
    final repository = FakeBookingFlowRepository(customerPhoneValue: null);
    final cubit = await _ready(repository);
    await cubit.confirm('u1');
    expect(cubit.state.confirmed, isNull);
    expect(cubit.state.errorMessage, BookingFlowStrings.ar.phoneRequired);
    await cubit.close();
  });

  test(
    'a typed number is kept in the account and the booking goes through',
    () async {
      final repository = FakeBookingFlowRepository(customerPhoneValue: null);
      final cubit = await _ready(repository);
      cubit.setCustomerPhone('01012345678');
      await cubit.confirm('u1');
      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.confirmed, isNotNull);
      expect(repository.customerPhoneValue, '01012345678');
      await cubit.close();
    },
  );

  test('a number the account already holds fills the field', () async {
    final repository = FakeBookingFlowRepository();
    final cubit = await _ready(repository);
    await cubit.loadCustomerPhone('u1');
    expect(cubit.state.customerPhone, '01000000000');
    await cubit.confirm('u1');
    expect(cubit.state.confirmed, isNotNull);
    await cubit.close();
  });

  test('junk is refused as a bad number, not as a missing one', () async {
    final repository = FakeBookingFlowRepository(customerPhoneValue: null);
    final cubit = await _ready(repository);
    cubit.setCustomerPhone('11111111111');
    await cubit.confirm('u1');
    expect(cubit.state.confirmed, isNull);
    expect(cubit.state.errorMessage, BookingFlowStrings.ar.phoneInvalid);
    await cubit.close();
  });

  test('the number rule takes the shapes people type', () {
    expect(normalizeCustomerPhone('01012345678'), '01012345678');
    expect(normalizeCustomerPhone('0101 234 5678'), '01012345678');
    expect(normalizeCustomerPhone('+201012345678'), '+201012345678');
    expect(normalizeCustomerPhone('00201012345678'), '+201012345678');
    expect(normalizeCustomerPhone('+20 101 234 5678'), '+201012345678');
    expect(normalizeCustomerPhone('+44 7700 900123'), '+447700900123');
    expect(normalizeCustomerPhone(''), isNull);
    expect(normalizeCustomerPhone('   '), isNull);
    expect(normalizeCustomerPhone('0111'), isNull);
    expect(normalizeCustomerPhone('11111111111'), isNull);
    expect(normalizeCustomerPhone('my number'), isNull);
  });

  testWidgets('the confirmation screen shows the field, filled in', (
    tester,
  ) async {
    final cubit = (await tester.runAsync(
      () => _ready(FakeBookingFlowRepository()),
    ))!;
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingConfirmScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
    final finder = find.byKey(const Key('booking.customer-phone'));
    expect(finder, findsOneWidget);
    expect(find.text('رقم الموبايل'), findsOneWidget);
    final field = tester.widget<TextField>(finder);
    expect(field.controller?.text, '01000000000');
    await cubit.close();
  });
}
