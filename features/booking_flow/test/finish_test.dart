import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('finish tells the host to close the booking flow', () async {
    final bus = EventBus();
    final cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: bus,
    );
    final future = bus.on<BookingFlowFinished>().first;
    cubit.finish();
    expect(await future, isA<BookingFlowFinished>());
    await cubit.close();
  });
}
