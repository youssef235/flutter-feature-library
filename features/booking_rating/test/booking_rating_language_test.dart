import 'package:app_core/app_core.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _target = ReviewTarget(
  bookingId: 'bk-1',
  title: 'Haircut today',
  subtitle: 'Karim Adel',
);

void main() {
  late EventBus eventBus;
  late BookingRatingCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingRatingCubit(
      repository: FakeBookingRatingRepository(),
      eventBus: eventBus,
    )..startReview(_target);
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the rating screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the stars' spoken names, the
    // criteria chips, the comment hint, the tip row and the two buttons.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: BookingRatingScreen(
            config: const BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rate the booking'), findsOneWidget);
    expect(find.text('Add your comment (optional)...'), findsOneWidget);
    expect(find.text('Leave a tip?'), findsOneWidget);
    expect(find.text('Send the rating'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
    // The five criteria chips, in the language the app speaks.
    for (final tag in ['Cleanliness', 'On time', 'Price', 'Service']) {
      expect(find.text(tag), findsOneWidget, reason: tag);
    }
    for (final arabic in [
      'تقييم الحجز',
      'ضيف تعليقك (اختياري)...',
      'هل تريد ترك بقشيش؟',
      'إرسال التقييم',
      'تخطَّ الآن',
      'النضافة',
      'السعر',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    // The tip row's «none» chip, and the stars' spoken name.
    expect(find.text('No'), findsOneWidget);
    await tester.tap(find.byKey(const Key('star_3')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('3 stars'), findsOneWidget);
  });

  testWidgets('a star count is refused in the app language', (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: BookingRatingScreen(
            config: const BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send the rating'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a star count first'), findsOneWidget);
    expect(find.text('اختر عدد النجوم أولًا'), findsNothing);
  });

  testWidgets('a saved review and the owner reply speak the app language', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // A review the customer already sent, so the saved card and the owner's
    // empty reply are on screen.
    final repo = FakeBookingRatingRepository()
      ..saved.add(
        const BookingReview(
          bookingId: 'bk-1',
          stars: 4,
          tags: [],
          comment: '',
          tipEgp: 0,
        ),
      );
    final savedCubit = BookingRatingCubit(repository: repo, eventBus: eventBus)
      ..startReview(_target);
    await tester.runAsync(() => savedCubit.loadMine('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: savedCubit,
          child: BookingRatingScreen(
            config: const BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your rating'), findsOneWidget);
    expect(find.text('4 of 5'), findsOneWidget);
    expect(find.text('Reply from the business owner'), findsOneWidget);
    expect(
      find.text('No reply yet. When the owner answers, you will find it here.'),
      findsOneWidget,
    );
    for (final arabic in ['تقييمك', 'رد صاحب النشاط', '٤ من ٥']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
