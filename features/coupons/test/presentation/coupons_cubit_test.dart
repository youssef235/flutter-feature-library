import 'package:app_core/app_core.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CouponsCubit', () {
    late CouponsCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      cubit = CouponsCubit(
        repository: FakeCouponsRepository(),
        eventBus: eventBus,
      );
      await cubit.loadFor('u-1');
    });

    test('loads the design wallet: three active, one expired, progress', () {
      expect(cubit.state.status, CouponsStatus.ready);
      expect(cubit.state.active.map((c) => c.code), [
        'SHARQ25',
        'FREEDLVR',
        'SWEET2',
      ]);
      expect(cubit.state.expired.single.code, 'FIRST40');
      expect(cubit.state.expired.single.state, CouponState.expired);
      expect(cubit.state.progress?.ordersRemaining, 2);
      expect(cubit.state.progress?.rewardTitle, 'كوبون خصم ٣٠٪');
    });

    test('use marks the coupon used and emits CouponUsed', () async {
      final events = <CouponUsed>[];
      eventBus.on<CouponUsed>().listen(events.add);

      final ok = await cubit.use('SHARQ25');

      expect(ok, isTrue);
      expect(cubit.state.active, hasLength(2));
      expect(
        cubit.state.expired.map((c) => c.code),
        containsAll(['SHARQ25', 'FIRST40']),
      );
      expect(
        cubit.state.expired.firstWhere((c) => c.code == 'SHARQ25').state,
        CouponState.used,
      );
      await Future<void>.delayed(Duration.zero);
      expect(events.single.code, 'SHARQ25');
      expect(events.single.title, 'خصم ٢٥٪ على أي طلب');
    });

    test('a second use fails with an Arabic message', () async {
      expect(await cubit.use('FREEDLVR'), isTrue);
      expect(await cubit.use('FREEDLVR'), isFalse);
      expect(cubit.state.status, CouponsStatus.failure);
      expect(cubit.state.errorMessage, contains('قبل كده'));
    });

    test('expired and unknown codes are refused', () async {
      expect(await cubit.use('FIRST40'), isFalse);
      expect(cubit.state.errorMessage, contains('منتهي'));
      expect(await cubit.use('NOPE'), isFalse);
      expect(cubit.state.errorMessage, contains('غير موجود'));
    });
  });
}
