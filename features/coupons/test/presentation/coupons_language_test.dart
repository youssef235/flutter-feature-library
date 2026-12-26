import 'package:app_core/app_core.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the coupons screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the two headings, the use
    // button and the progress card.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = CouponsCubit(
      repository: FakeCouponsRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CouponsScreen(config: CouponsConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coupons and offers'), findsOneWidget);
    expect(find.textContaining('Available to use ('), findsOneWidget);
    expect(find.text('Use'), findsWidgets);
    for (final arabic in [
      'الكوبونات والعروض',
      'منتهية',
      'استخدام',
      'قريب من كوبون جديد!',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
    expect(find.textContaining('صالحة للاستخدام'), findsNothing);
  });

  test('the counters and the progress line follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = CouponsStrings.forAppLanguage;
    expect(en.available(en.count(3)), 'Available to use (3)');
    expect(
      en.progressBody('2', 'Free delivery'),
      'Order 2 more orders and win Free delivery',
    );
    expect(
      en.progressBody('1', 'Free delivery'),
      'Order 1 more order and win Free delivery',
    );
    // A coupon the shop named in Arabic keeps its words and its own run.
    expect(
      en.progressBody('2', 'كوبون خصم ٣٠٪'),
      'Order 2 more orders and win \u2068كوبون خصم ٣٠٪\u2069',
    );

    AppMoney.apply(languageCode: 'ar');
    final ar = CouponsStrings.forAppLanguage;
    expect(ar.available(ar.count(3)), 'صالحة للاستخدام (٣)');
    expect(
      ar.progressBody('٢', 'توصيل مجاني'),
      'اطلب ٢ مرات إضافية واكسب توصيل مجاني',
    );
  });
}
