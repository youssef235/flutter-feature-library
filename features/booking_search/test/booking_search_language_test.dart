import 'package:app_core/app_core.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;

  setUp(() => eventBus = EventBus());
  tearDown(() => eventBus.dispose());

  testWidgets('the search screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the chips, the helper line,
    // the empty line and the hint.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = BookingSearchCubit(
      repository: FakeBookingSearchRepository(),
      eventBus: eventBus,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(config: BookingSearchConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search'), findsOneWidget);
    for (final chip in ['Nearest', 'Best rated', 'Cheapest', 'Open now']) {
      expect(find.text(chip), findsOneWidget, reason: chip);
    }
    expect(find.text('Search for a salon, clinic, gym...'), findsOneWidget);
    for (final arabic in [
      'البحث',
      'الأقرب',
      'الأعلى تقييم',
      'الأرخص',
      'مفتوح دلوقتي',
      'ابحث عن صالون، عيادة، جيم...',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('an empty result speaks the app language', (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = BookingSearchCubit(
      repository: FakeBookingSearchRepository(),
      eventBus: eventBus,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSearchScreen(config: BookingSearchConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // A word nothing matches: the screen says so in the app's language.
    await tester.runAsync(() => cubit.searchFor('zzzz'));
    await tester.pumpAndSettle();

    expect(
      find.text('No results for "zzzz". Try another word.'),
      findsOneWidget,
    );
    expect(find.textContaining('مفيش نتايج'), findsNothing);
  });

  test('distances and ratings follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(distanceLabel(800), '800 m');
    expect(distanceLabel(1400), '1.4 km');
    expect(ratingLabel(4.8), '★ 4.8');

    AppMoney.apply(languageCode: 'ar');
    expect(distanceLabel(800), '٨٠٠ م');
    expect(distanceLabel(1400), '١٫٤ كم');
    expect(ratingLabel(4.8), '★ ٤٫٨');
  });
}
