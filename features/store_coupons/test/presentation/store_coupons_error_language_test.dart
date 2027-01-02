import 'package:app_core/app_core.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_test/flutter_test.dart';

/// A coupon the server refuses answers in the app's own language: English for
/// an English app, and the same Arabic letters as before for an Arabic one.
void main() {
  late EventBus bus;
  late StoreCouponsCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = StoreCouponsCubit(
      repository: FakeStoreCouponsRepository(),
      eventBus: bus,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> unknownCode() async {
    await cubit.loadFor('u1');
    await cubit.use('u1', 'NO-SUCH-CODE');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);

    expect(await unknownCode(), 'That coupon is not there');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);

    expect(await unknownCode(), 'هذا الكوبون غير موجود');
  });
}
