import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

/// A booking the server refuses answers in the app's own language: English
/// for an English app, and the same Arabic letters as before for an Arabic one.
void main() {
  late EventBus bus;
  late BookingFlowCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: bus,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> unknownService() async {
    await cubit.startFlow(
      serviceId: 'no-such-service',
      packageName: 'باقة',
      specialistName: 'ريم',
      venueName: 'مركز',
      durationMin: 45,
      priceEgp: 300,
    );
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);

    expect(await unknownService(), 'That is no longer there.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);

    expect(await unknownService(), 'هذه الخدمة غير موجودة');
  });
}
