import 'package:app_core/app_core.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('the coupons wallet speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, both section headings, the
    // empty line, the use button and each coupon's state word.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCouponsScreen(userId: 'u1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coupons'), findsOneWidget);
    expect(find.text('Available to you'), findsOneWidget);
    expect(find.text('You used these before'), findsOneWidget);
    expect(find.text('Use'), findsWidgets);
    for (final arabic in [
      'الكوبونات',
      'متاحة ليك',
      'اتستخدمتها قبل كده',
      'استخدام',
      'مستخدم',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  test('a coupon state reads in the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(StoreCouponState.active.label, 'Use');
    expect(StoreCouponState.used.label, 'Used');
    expect(StoreCouponState.expired.label, 'Expired');

    AppMoney.apply(languageCode: 'ar');
    expect(StoreCouponState.active.label, 'استخدام');
    expect(StoreCouponState.used.label, 'مستخدم');
    expect(StoreCouponState.expired.label, 'منتهي');
  });
}
