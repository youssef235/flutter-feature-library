import 'package:app_core/app_core.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// A discount code the server does not know answers in the app's own language.
void main() {
  late EventBus bus;
  late CartCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = CartCubit(repository: FakeCartRepository(), eventBus: bus);
  });

  tearDown(() => cubit.close());

  Future<String?> unknownCode() async {
    await cubit.loadFor('u1');
    await cubit.applyCoupon('NO-SUCH-CODE');
    return cubit.state.couponError;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await unknownCode(), 'That discount code is not right.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await unknownCode(), 'كود الخصم هذا غير صحيح.');
  });
}
