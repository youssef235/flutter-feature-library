import 'package:app_core/app_core.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:flutter_test/flutter_test.dart';

/// A second rating of the same order answers in the app's own language.
void main() {
  late EventBus bus;
  late FakeRatingsRepository repository;
  late RatingCubit cubit;

  const context = RatingContext(
    orderId: 1039,
    restaurantName: 'مطعم',
    orderNumberLabel: '#١٠٣٩',
    deliveredLabel: 'اتسلّم',
  );

  setUp(() {
    bus = EventBus();
    repository = FakeRatingsRepository();
    cubit = RatingCubit(repository: repository, eventBus: bus);
  });

  tearDown(() => cubit.close());

  Future<String?> secondRating() async {
    cubit.loadFor('u1');
    cubit.startRating(context);
    cubit.setFoodRating(5);
    await cubit.submit();
    cubit.startRating(context);
    cubit.setFoodRating(4);
    await cubit.submit();
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await secondRating(), 'You already rated this order.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await secondRating(), 'قيّمت هذا الطلب من قبل.');
  });
}
