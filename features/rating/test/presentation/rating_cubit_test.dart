import 'package:app_core/app_core.dart';
import 'package:feature_rating/feature_rating.dart';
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
  group('RatingCubit', () {
    late RatingCubit cubit;
    late EventBus eventBus;

    setUp(() {
      eventBus = EventBus();
      cubit = RatingCubit(
        repository: FakeRatingsRepository(),
        eventBus: eventBus,
      );
      cubit.loadFor('u-1');
      cubit.startRating(sampleContext);
    });

    test('isRated reads the backend, not local state', () async {
      expect(await cubit.isRated(1039), isFalse);
      cubit.setFoodRating(4);
      cubit.setCourierRating(5);
      await cubit.submit();
      expect(cubit.state.status, RatingStatus.submitted);
      expect(await cubit.isRated(1039), isTrue);
      expect(await cubit.isRated(1040), isFalse);
    });

    test('isRated answers no before sign-in instead of throwing', () async {
      final anon = RatingCubit(
        repository: FakeRatingsRepository(),
        eventBus: EventBus(),
      );
      expect(await anon.isRated(1039), isFalse);
    });

    test('needs food stars before submit', () {
      expect(cubit.state.canSubmit, isFalse);
      cubit.setFoodRating(5);
      expect(cubit.state.canSubmit, isFalse); // courier still missing
      cubit.setCourierRating(4);
      expect(cubit.state.canSubmit, isTrue);
    });

    test('tags toggle within the design catalog only', () {
      cubit.toggleTag('الأكل طازج');
      cubit.toggleTag('وسخ'); // not in the catalog: ignored
      expect(cubit.state.tags, {'الأكل طازج'});
      cubit.toggleTag('الأكل طازج');
      expect(cubit.state.tags, isEmpty);
    });

    test('tapping the selected tip again clears it', () {
      cubit.setTip(10);
      expect(cubit.state.tipAmount, 10);
      cubit.setTip(10);
      expect(cubit.state.tipAmount, 0);
    });

    test('submit persists, keeps tag order, and emits OrderRated', () async {
      final events = <OrderRated>[];
      final sub = eventBus.on<OrderRated>().listen(events.add);
      cubit.setFoodRating(5);
      cubit.setCourierRating(5);
      cubit.toggleTag('الصوص حلو');
      cubit.toggleTag('الأكل طازج');
      cubit.setTip(10);
      cubit.setNote('الطلب كان ممتاز');

      await cubit.submit();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, RatingStatus.submitted);
      expect(events.single.orderId, 1039);
      final saved = await cubit.test_repository.ratingOf('u-1', 1039);
      expect(saved!.foodRating, 5);
      // Tags go out in catalog order, not tap order.
      expect(saved.tags, ['الأكل طازج', 'الصوص حلو']);
      sub.cancel();
    });

    test(
      'a second rating for the same order surfaces the server failure',
      () async {
        cubit.setFoodRating(5);
        cubit.setCourierRating(5);
        await cubit.submit();

        cubit.startRating(sampleContext);
        cubit.setFoodRating(4);
        cubit.setCourierRating(4);
        await cubit.submit();

        expect(cubit.state.status, RatingStatus.failure);
        expect(cubit.state.errorMessage, isNotNull);
      },
    );
  });
}
