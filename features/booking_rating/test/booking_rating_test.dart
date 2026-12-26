import 'package:app_core/app_core.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _target = ReviewTarget(
  bookingId: 'bk-1',
  title: 'إيه رأيك في حلاقة النهاردة؟',
  subtitle: 'كريم عادل',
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

  testWidgets('a rating opened with no booking still offers a way out', (
    tester,
  ) async {
    var closed = 0;
    final empty = BookingRatingCubit(
      repository: FakeBookingRatingRepository(),
      eventBus: eventBus,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: empty,
          child: BookingRatingScreen(
            config: const BookingRatingConfig(),
            userId: 'u1',
            onClose: () => closed++,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('rating_empty')), findsOneWidget);
    expect(find.text('تقييم الحجز'), findsOneWidget);
    await tester.tap(find.byKey(const Key('rating_close')));
    await tester.pump();
    expect(closed, 1);
  });

  test('closing with no target still tells the host to leave', () {
    final empty = BookingRatingCubit(
      repository: FakeBookingRatingRepository(),
      eventBus: eventBus,
    );
    final heard = expectLater(
      eventBus.on<BookingReviewSkipped>(),
      emits(isA<BookingReviewSkipped>()),
    );
    empty.closeScreen();
    return heard;
  });

  test('config defaults and fromMap', () {
    expect(const BookingRatingConfig().tipsEnabled, isTrue);
    expect(
      BookingRatingConfig.fromMap(const {'tips_enabled': 'no'}).tipsEnabled,
      isFalse,
    );
    expect(
      () => BookingRatingConfig.fromMap(const {'tips_enabled': 'x'}),
      throwsArgumentError,
    );
  });

  test('DTO round trips the backend shape', () {
    const r = BookingReview(
      bookingId: 'b',
      stars: 4,
      tags: ['السعر'],
      comment: 'c',
      tipEgp: 10,
    );
    final json = ReviewDto.requestJson(r);
    expect(json['tipEgp'], 10);
    final back = ReviewDto.fromJson({...json, 'createdAt': 'x'});
    expect(back.tags, ['السعر']);
  });

  test('submit sends stars, tags in design order and emits', () async {
    cubit.setStars(4);
    cubit.toggleTag('السعر');
    cubit.toggleTag('النضافة');
    cubit.setTip(20);
    final done = expectLater(
      eventBus.on<BookingReviewSubmitted>(),
      emits(
        isA<BookingReviewSubmitted>()
            .having((e) => e.stars, 'stars', 4)
            .having((e) => e.tipEgp, 'tip', 20),
      ),
    );
    await cubit.submit('u1');
    await done;
    expect(cubit.state.status, BookingRatingStatus.done);
  });

  test('a second review of the same booking fails', () async {
    cubit.setStars(5);
    await cubit.submit('u1');
    cubit.startReview(_target);
    cubit.setStars(5);
    await cubit.submit('u1');
    expect(cubit.state.status, BookingRatingStatus.failure);
    expect(cubit.state.errorMessage, isNotEmpty);
  });

  test('the form opens with no stars chosen', () {
    // Five filled stars on open made «إرسال التقييم» send a five-star review
    // the customer never picked.
    expect(cubit.state.stars, 0);
  });

  test('submitting with no stars chosen sends nothing and says why', () async {
    final done = eventBus.on<BookingReviewSubmitted>();
    await cubit.submit('u1');
    expect(cubit.state.status, BookingRatingStatus.idle);
    expect(cubit.state.errorMessage, 'اختر عدد النجوم أولًا');
    // Nothing reached the server, so the booking is still rateable.
    cubit.setStars(3);
    await cubit.submit('u1');
    expect(cubit.state.status, BookingRatingStatus.done);
    await done;
  });

  test('skip emits the skipped event', () async {
    final s = expectLater(
      eventBus.on<BookingReviewSkipped>(),
      emits(isA<BookingReviewSkipped>()),
    );
    cubit.skip();
    await s;
  });

  test('the reviews endpoint answers a list with the owner reply', () {
    final list = ReviewDto.listFromJson(const {
      'reviews': [
        {
          'bookingId': 'bk-1',
          'stars': 2,
          'tags': <String>[],
          'comment': '',
          'tipEgp': 0,
          'reply': 'شكرًا لتقييمك، نورتنا',
        },
      ],
    });
    expect(list.single.reply, 'شكرًا لتقييمك، نورتنا');
    expect(list.single.stars, 2);
  });

  testWidgets('a review the owner answered shows the reply under it', (
    tester,
  ) async {
    final rated = BookingRatingCubit(
      repository: _ReviewedRepository(),
      eventBus: eventBus,
    )..startReview(_target);
    await rated.loadMine('u1');

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: rated,
          child: const BookingRatingScreen(
            config: BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('rating_saved')), findsOneWidget);
    expect(find.text('تقييمك'), findsOneWidget);
    expect(find.text('رد صاحب النشاط'), findsOneWidget);
    expect(find.text('شكرًا لتقييمك، نورتنا'), findsOneWidget);
    // The rating form is not offered a second time.
    expect(find.text('إرسال التقييم'), findsNothing);
  });

  testWidgets('a review nobody answered yet says so', (tester) async {
    final rated = BookingRatingCubit(
      repository: _ReviewedRepository(reply: ''),
      eventBus: eventBus,
    )..startReview(_target);
    await rated.loadMine('u1');

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: rated,
          child: const BookingRatingScreen(
            config: BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('لم يردّ على تقييمك بعد. عندما يرد ستجده هنا.'), findsOneWidget);
  });

  testWidgets('b10 shows stars, chips, tips and both buttons', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingRatingScreen(
            config: BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    expect(find.text('إيه رأيك في حلاقة النهاردة؟'), findsOneWidget);
    expect(find.text('الدقة في الميعاد'), findsOneWidget);
    expect(find.text('هل تريد ترك بقشيش؟'), findsOneWidget);
    expect(find.text('إرسال التقييم'), findsOneWidget);
    expect(find.text('تخطَّ الآن'), findsOneWidget);
    await tester.tap(find.byKey(const Key('star_2')));
    await tester.pump();
    expect(cubit.state.stars, 2);
  });

  testWidgets('every star names its count for a screen reader', (tester) async {
    // Five bare icons read as «زر» five times: a customer on a screen reader
    // cannot tell which star he is choosing.
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingRatingScreen(
            config: BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    const names = ['١', '٢', '٣', '٤', '٥'];
    for (var i = 1; i <= 5; i++) {
      expect(find.bySemanticsLabel('${names[i - 1]} نجوم'), findsOneWidget);
    }
  });

  testWidgets('tips off hides the tip choices', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingRatingScreen(
            config: BookingRatingConfig(tipsEnabled: false),
            userId: 'u1',
          ),
        ),
      ),
    );
    expect(find.text('هل تريد ترك بقشيش؟'), findsNothing);
  });

  testWidgets('no target shows a message, not a blank screen', (tester) async {
    final fresh = BookingRatingCubit(
      repository: FakeBookingRatingRepository(),
      eventBus: eventBus,
    );
    addTearDown(fresh.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: fresh,
          child: const BookingRatingScreen(
            config: BookingRatingConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('rating_empty')), findsOneWidget);
  });
}

/// A customer who already rated booking bk-1.
final class _ReviewedRepository implements BookingRatingRepository {
  _ReviewedRepository({this.reply = 'شكرًا لتقييمك، نورتنا'});

  final String reply;

  @override
  Future<BookingReview> submit(String userId, BookingReview review) async =>
      review;

  @override
  Future<List<BookingReview>> mine(String userId) async => [
    BookingReview(
      bookingId: 'bk-1',
      stars: 2,
      tags: const [],
      comment: 'الخدمة كانت كويسة',
      tipEgp: 0,
      reply: reply,
    ),
  ];
}
