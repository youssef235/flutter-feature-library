import 'package:app_core/app_core.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _context = RatingContext(
  orderId: 1039,
  restaurantName: 'Sharq',
  orderNumberLabel: '1039',
  deliveredLabel: 'yesterday at 8:40 PM',
  courierName: 'Mohamed Sami',
  deliveryMinutes: 27,
);

void main() {
  Future<RatingCubit> pump(
    WidgetTester tester, {
    RatingContext? context,
    bool start = true,
  }) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = RatingCubit(
      repository: FakeRatingsRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() async => cubit.loadFor('u-1'));
    if (start) cubit.startRating(context ?? _context);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: RatingScreen(config: const RatingConfig(), onSkip: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('the rating screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said.
    await pump(tester);

    expect(find.text('Rate the order'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Send the rating'), findsOneWidget);
    expect(find.text('Did you like the order from Sharq?'), findsOneWidget);
    expect(find.text('Order 1039 — yesterday at 8:40 PM'), findsOneWidget);
    expect(find.text('Write your note (optional)...'), findsOneWidget);
    expect(find.text('Rate the courier'), findsOneWidget);
    expect(find.text('Courier Mohamed Sami'), findsOneWidget);
    expect(find.text('Delivered your order in 27 minutes'), findsOneWidget);
    expect(find.text('Tip the courier (optional)'), findsOneWidget);
    expect(find.text('Another amount'), findsOneWidget);
    for (final tag in [
      'The food was fresh',
      'It arrived hot',
      'The packaging was great',
      'The portion was enough',
      'The sauce was good',
    ]) {
      expect(find.text(tag), findsOneWidget, reason: tag);
    }
    for (final arabic in [
      'تقييم الطلب',
      'تخطي',
      'إرسال التقييم',
      'تقييم الطيار',
      'إكرامية للطيار (اختياري)',
      'الأكل طازج',
      'مبلغ آخر',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    // A star's spoken name, and the «submitted» word.
    // Two rows: the food and the courier.
    expect(find.bySemanticsLabel('4 stars'), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('rating.food.5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rating.courier.5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('rating.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Thanks for your rating!'), findsOneWidget);
    expect(find.text('شكرًا على تقييمك!'), findsNothing);
  });

  testWidgets(
    'no order, no minutes: the screen still speaks the app language',
    (tester) async {
      await pump(tester, start: false);
      // The empty state's own words.
      expect(find.text('No order picked to rate'), findsOneWidget);
      expect(
        find.text('Open the rating from a delivered order to rate it.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('a courier without delivery minutes shows no time line', (
    tester,
  ) async {
    await pump(
      tester,
      context: const RatingContext(
        orderId: 1039,
        restaurantName: 'Sharq',
        orderNumberLabel: '1039',
        deliveredLabel: 'yesterday',
        courierName: 'Mohamed Sami',
      ),
    );
    expect(find.text('Rate the courier'), findsOneWidget);
    expect(find.textContaining('Delivered your order in'), findsNothing);
    expect(find.textContaining('null'), findsNothing);
  });
}
