import 'package:app_core/app_core.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:flutter_test/flutter_test.dart';

/// A second review of the same booking answers in the app's own language.
void main() {
  late EventBus bus;
  late BookingRatingCubit cubit;

  const target = ReviewTarget(
    bookingId: 'bk-1',
    title: 'حلاقة',
    subtitle: 'مركز',
  );

  setUp(() {
    bus = EventBus();
    cubit = BookingRatingCubit(
      repository: FakeBookingRatingRepository(),
      eventBus: bus,
    );
  });

  tearDown(() => cubit.close());

  Future<String?> secondReview() async {
    cubit.startReview(target);
    cubit.setStars(5);
    await cubit.submit('u1');
    cubit.startReview(target);
    cubit.setStars(4);
    await cubit.submit('u1');
    return cubit.state.errorMessage;
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await secondReview(), 'You already reviewed this booking.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await secondReview(), 'قيّمت هذا الحجز من قبل');
  });
}
