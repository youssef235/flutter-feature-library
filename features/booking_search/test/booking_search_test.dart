import 'package:app_core/app_core.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingSearchCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingSearchCubit(
      repository: FakeBookingSearchRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('config defaults and fromMap', () {
    expect(const BookingSearchConfig().sortEnabled, isTrue);
    expect(
      BookingSearchConfig.fromMap(const {
        'search_sort_enabled': 'no',
      }).sortEnabled,
      isFalse,
    );
    expect(
      () => BookingSearchConfig.fromMap(const {'search_sort_enabled': 'x'}),
      throwsArgumentError,
    );
  });

  test('DTO maps the backend shape and labels use Arabic digits', () {
    final r = SearchDto.fromJson({
      'query': 'سبا',
      'results': [
        {
          'id': 'v',
          'name': 'n',
          'category': 'c',
          'rating': 4.8,
          'distanceM': 1400,
          'fromEgp': 450,
          'availability': 'بكرة',
          'openNow': false,
        },
      ],
    });
    expect(r.venues.single.fromEgp, 450);
    expect(distanceLabel(800), '٨٠٠ م');
    expect(distanceLabel(1400), '١٫٤ كم');
    expect(ratingLabel(4.8), '★ ٤٫٨');
  });

  test('a venue with no rating yet does not break the search', () {
    // The live API answers rating: null for a venue nobody rated, and casting
    // it threw — the screen spun forever on an answer the server had already
    // sent (seen live on عيادة سمايل كير).
    final r = SearchDto.fromJson({
      'query': 'أسنان',
      'total': 1,
      'results': [
        {
          'id': 'bvn-smilecare',
          'name': 'عيادة سمايل كير',
          'category': 'أسنان',
          'rating': null,
          'distanceM': 2000,
          'fromEgp': 300,
          'availability': 'أقرب موعد بكرة',
          'openNow': false,
        },
      ],
    });
    expect(r.venues.single.rating, 0);
    expect(r.venues.single.name, 'عيادة سمايل كير');
  });

  test('the count is the server total, not the rows it sent', () {
    final r = SearchDto.fromJson({
      'query': 'سبا',
      'sort': 'nearest',
      'total': 40,
      'results': [
        {
          'id': 'v',
          'name': 'n',
          'category': 'c',
          'rating': 4.8,
          'distanceM': 1400,
          'fromEgp': 450,
          'availability': 'بكرة',
          'openNow': false,
        },
      ],
    });
    expect(r.total, 40);
    expect(r.venues, hasLength(1));
    // A reply without the field falls back to what it carried.
    expect(SearchDto.fromJson({'query': '', 'results': const []}).total, 0);
  });

  test('the home specialties find matching venues', () async {
    // Each specialty on the bookings home pre-fills the search with its
    // name; every one of them must land on results, not an empty page.
    await cubit.searchFor('حلاقة');
    expect(cubit.state.venues.first.name, 'صالون إليجانس');
    await cubit.searchFor('أسنان');
    expect(cubit.state.venues.first.name, 'عيادة سمايل كير');
    await cubit.searchFor('تدريب');
    expect(cubit.state.venues.map((v) => v.name), contains('برو ترينر ستوديو'));
    await cubit.searchFor('سبا');
    expect(cubit.state.venues, hasLength(5));
  });

  test('sorting reorders and open filters', () async {
    await cubit.searchFor('سبا');
    expect(cubit.state.venues, hasLength(5));
    expect(cubit.state.venues.first.name, 'سبا سيرين');
    await cubit.setSort(SearchSort.rating);
    expect(cubit.state.venues.first.name, 'مركز النيل الطبي');
    await cubit.setSort(SearchSort.cheapest);
    expect(cubit.state.venues.first.name, 'جيم باور زون');
    await cubit.setSort(SearchSort.open);
    expect(cubit.state.venues, hasLength(3));
  });

  test('selecting a venue emits the event', () async {
    await cubit.searchFor('سبا');
    final e = expectLater(
      eventBus.on<BookingSearchVenueSelected>(),
      emits(
        isA<BookingSearchVenueSelected>().having(
          (x) => x.venueName,
          'name',
          'سبا سيرين',
        ),
      ),
    );
    cubit.select(cubit.state.venues.first);
    await e;
  });

  testWidgets('b11 shows the count, chips and cards', (tester) async {
    await tester.runAsync(() => cubit.searchFor('سبا'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(config: BookingSearchConfig()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('٥ نتايج قريبة منك'), findsOneWidget);
    expect(find.text('الأعلى تقييم'), findsOneWidget);
    expect(find.text('سبا سيرين'), findsOneWidget);
    expect(find.text('من ٤٥٠ ج.م'), findsOneWidget);
  });

  test('typing waits for a pause and then searches once', () async {
    cubit.onQueryChanged('س', debounce: const Duration(milliseconds: 30));
    cubit.onQueryChanged('سب', debounce: const Duration(milliseconds: 30));
    cubit.onQueryChanged('سبا', debounce: const Duration(milliseconds: 30));
    expect(cubit.state.query, '');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(cubit.state.query, 'سبا');
    expect(cubit.state.status, BookingSearchStatus.ready);
  });

  testWidgets('typing keeps the text and searches without Enter', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(config: BookingSearchConfig()),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('search_field')), 'سبا');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(cubit.state.query, 'سبا');
    final field = tester.widget<TextField>(
      find.byKey(const Key('search_field')),
    );
    expect(field.controller!.text, 'سبا');
  });

  testWidgets('the screen opens with venues, never blank', (tester) async {
    // Measured live: opening البحث from «المزيد» showed a search box and four
    // chips over an empty page — no venues, no message, no spinner — until a
    // chip was tapped.
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(config: BookingSearchConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(cubit.state.status, isNot(BookingSearchStatus.idle));
    expect(
      find.textContaining('نتايج'),
      findsOneWidget,
      reason: 'the open screen has to say what it found',
    );
  });

  testWidgets('sort off hides the chips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(
            config: BookingSearchConfig(sortEnabled: false),
          ),
        ),
      ),
    );
    expect(find.text('الأقرب'), findsNothing);
    // The screen runs its first search on open (a blank screen told the
    // customer the app had nothing for him), so let that settle.
    await tester.pumpAndSettle();
  });
}
