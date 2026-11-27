import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

class _Throwing implements BookingFlowRepository {
  @override
  Future<BookingAvailability> availability(String serviceId) async =>
      throw Exception('network down');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a network error ends in failure, not an endless spinner', () async {
    final cubit = BookingFlowCubit(
      repository: _Throwing(),
      eventBus: EventBus(),
    );
    await cubit.startFlow(
      serviceId: 's',
      packageName: 'p',
      specialistName: 'x',
      venueName: 'v',
      durationMin: 45,
      priceEgp: 100,
    );
    expect(cubit.state.status, BookingFlowStatus.failure);
    expect(cubit.state.errorMessage, isNotEmpty);
    await cubit.close();
  });
}
