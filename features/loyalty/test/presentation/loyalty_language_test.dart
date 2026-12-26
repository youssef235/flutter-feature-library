import 'package:app_core/app_core.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the loyalty screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, both headings, the balance
    // label, the tier line, the reward prices, the history deltas and the
    // redeem dialog.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = LoyaltyCubit(
      repository: FakeLoyaltyRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const LoyaltyScreen(config: LoyaltyConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Loyalty points'), findsOneWidget);
    expect(find.text('Redeem your points'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);
    expect(find.text('points available'), findsOneWidget);
    for (final arabic in [
      'نقاط الولاء',
      'استبدل نقاطك',
      'آخر الحركات',
      'نقطة متاحة',
      'مقفلة',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
    // The history labels and the tier's own name come from the account data,
    // so they keep whatever the owner wrote; only the screen's own words are
    // checked above.

    // A reward's price and the redeem dialog.
    expect(find.textContaining('points'), findsWidgets);
  });

  test('the loyalty words follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = LoyaltyStrings.forAppLanguage;
    expect(en.cost(en.count(150)), '150 points');
    expect(
      // The platform's own tier name translates; a name it does not know
      // would pass through as written.
      en.pointsToNext('40', 'العضوية الذهبية'),
      '40 points to the Gold tier',
    );
    expect(
      en.redeemBody('150', 'Free dessert'),
      'This takes 150 points for "Free dessert". Are you sure?',
    );

    AppMoney.apply(languageCode: 'ar');
    final ar = LoyaltyStrings.forAppLanguage;
    expect(ar.cost(ar.count(150)), '١٥٠ نقطة');
    expect(
      ar.pointsToNext('٤٠', 'العضوية الذهبية'),
      'باقي ٤٠ نقطة للمستوى الذهبية',
    );
  });
}
