import 'package:app_core/app_core.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

/// A coupon the server refuses answers in the app's own language.
void main() {
  late EventBus bus;
  late CouponsCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = CouponsCubit(repository: FakeCouponsRepository(), eventBus: bus);
  });

  tearDown(() => cubit.close());

  Future<String?> unknownCoupon() async {
    await cubit.loadFor('u1');
    await cubit.use('NO-SUCH-CODE');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownCoupon(), 'That coupon is not there');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownCoupon(), 'هذا الكوبون غير موجود');
  });
}
