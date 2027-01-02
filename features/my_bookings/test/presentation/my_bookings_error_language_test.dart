import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';

/// A booking the server does not have answers in the app's own language.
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

  tearDown(() => cubit.close());

  Future<String?> unknownBooking() async {
    await cubit.loadFor('u1');
    await cubit.cancel('u1', 'no-such-booking');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownBooking(), 'That booking does not exist.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownBooking(), 'هذا الحجز غير موجود');
  });
}
