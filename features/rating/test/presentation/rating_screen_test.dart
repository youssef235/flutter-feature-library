import 'package:app_core/app_core.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_rating/src/presentation/screens/rating_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const sampleContext = RatingContext(
  orderId: 1039,
  restaurantName: 'مطعم الشرق',
  orderNumberLabel: '#١٠٣٩',
  deliveredLabel: 'اتسلّم أمس ٨:٤٠ م',
  courierName: 'محمد سامي',
  deliveryMinutes: 27,
);

void main() {
  group('Rating screen (r13)', () {
    testWidgets('renders the full form: tags, note, courier, tip, submit',
        (tester) async {
      final cubit = RatingCubit(
          repository: FakeRatingsRepository(), eventBus: EventBus());
      cubit.loadFor('u-1');
      cubit.startRating(sampleContext);
      var skipped = false;

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: RatingScreen(
              config: const RatingConfig(), onSkip: () => skipped = true),
        ),
      ));

      expect(find.text('تقييم الطلب'), findsOneWidget);
      expect(find.text('عجبك الطلب من مطعم الشرق؟'), findsOneWidget);
      expect(find.text('طلب #١٠٣٩ — اتسلّم أمس ٨:٤٠ م'), findsOneWidget);
      expect(find.text('الأكل طازج'), findsOneWidget);
      expect(find.text('وصل ساخن'), findsOneWidget);
      expect(find.text('اكتب ملاحظتك (اختياري)...'), findsOneWidget);
      expect(find.text('تقييم الطيار'), findsOneWidget);
      expect(find.text('م محمد سامي وصّل طلبك في 27 دقيقة'), findsOneWidget);
      expect(find.text('إرسال التقييم'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rating.skip')));
      expect(skipped, isTrue);
    });

    testWidgets('submit stays disabled until food and courier are rated',
        (tester) async {
      final cubit = RatingCubit(
          repository: FakeRatingsRepository(), eventBus: EventBus());
      cubit.loadFor('u-1');
      cubit.startRating(sampleContext);

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: RatingScreen(config: const RatingConfig(), onSkip: () {}),
        ),
      ));

      final button = tester.widget<FilledButton>(
          find.byKey(const Key('rating.submit')));
      expect(button.onPressed, isNull);

      await tester.tap(find.byKey(const Key('rating.food.5')));
      await tester.pump();
      expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('rating.submit')))
              .onPressed,
          isNull);

      await tester.tap(find.byKey(const Key('rating.courier.5')));
      await tester.pump();
      expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('rating.submit')))
              .onPressed,
          isNotNull);
    });

    testWidgets('disabled tip config hides the tip picker', (tester) async {
      final cubit = RatingCubit(
          repository: FakeRatingsRepository(), eventBus: EventBus());
      cubit.loadFor('u-1');
      cubit.startRating(sampleContext);

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: RatingScreen(
              config: const RatingConfig(courierTipEnabled: false),
              onSkip: () {}),
        ),
      ));

      expect(find.text('إكرامية للطيار (اختياري)'), findsNothing);
      expect(find.byKey(const Key('rating.tip.10')), findsNothing);
    });
  });
}
