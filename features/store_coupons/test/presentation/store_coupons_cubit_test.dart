import 'package:app_core/app_core.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late StoreCouponsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCouponsCubit(
      repository: FakeStoreCouponsRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the wallet loads the design sections', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.status, StoreCouponsStatus.ready);
    expect(cubit.state.available, hasLength(3));
    expect(cubit.state.available.map((c) => c.code), [
      'SEASON30',
      'WELCOME100',
      'FREESHIP',
    ]);
    expect(cubit.state.history, hasLength(2));
    expect(
      cubit.state.history.map((c) => c.state),
      containsAll([StoreCouponState.expired, StoreCouponState.used]),
    );
  });

  test('استخدام moves the coupon to history and emits the event', () async {
    await cubit.loadFor('u1');
    final used = expectLater(
      eventBus.on<StoreCouponUsed>(),
      emits(isA<StoreCouponUsed>()),
    );
    await cubit.use('u1', 'FREESHIP');
    await used;
    expect(cubit.state.available, hasLength(2));
    expect(cubit.state.history.first.code, 'FREESHIP');
    expect(cubit.state.history.first.state, StoreCouponState.used);
  });

  test('reusing a coupon fails loudly in place', () async {
    await cubit.loadFor('u1');
    await cubit.use('u1', 'REF50');
    expect(cubit.state.errorMessage, isNotEmpty);
    expect(cubit.state.usingCode, isNull);
    expect(cubit.state.available, hasLength(3));
  });
}
