import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus bus;
  late BookingCatalogCubit cubit;
  late List<BookingNavDestination> requested;
  late List<String?> queries;

  setUp(() {
    bus = EventBus();
    cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
    requested = [];
    queries = [];
    bus.on<BookingNavRequested>().listen((e) {
      requested.add(e.destination);
      queries.add(e.query);
    });
  });
  tearDown(() => bus.dispose());

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingHomeScreen(config: BookingCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('the greeting is text and the avatar is a named button', (
    tester,
  ) async {
    // Measured live on the clinic preview: the greeting row reached the reader
    // as one button reading «مساء الخير محتاج تحجز إيه النهاردة؟», so the only
    // way to the profile said nothing about going there.
    final semantics = tester.ensureSemantics();
    await pumpHome(tester);

    // The nav bar's «حسابي» tab plus the avatar's own button.
    expect(find.bySemanticsLabel('حسابي'), findsNWidgets(2));
    final greeting = tester.getSemantics(
      find.text('محتاج تحجز إيه النهاردة؟'),
    );
    expect(greeting.flagsCollection.isButton, isFalse);
    semantics.dispose();
  });

  testWidgets('without a profile screen the avatar is not a button', (
    tester,
  ) async {
    // Measured live on the clinic preview (no profile feature composed): the
    // avatar announced «حسابي» and pressing it did nothing at all.
    final semantics = tester.ensureSemantics();
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingHomeScreen(
            config: BookingCatalogConfig(),
            profileEnabled: false,
          ),
        ),
      ),
    );
    await tester.pump();

    // The home's own nav bar has a «حسابي» tab; the avatar must not add a
    // second one when there is no profile screen behind it.
    expect(find.bySemanticsLabel('حسابي'), findsOneWidget);
    await tester.tap(find.byType(AppIcon).first, warnIfMissed: false);
    await tester.pump();
    expect(requested, isEmpty);
    semantics.dispose();
  });

  testWidgets('bottom tabs, search and specialties ask the host to navigate', (
    tester,
  ) async {
    await pumpHome(tester);
    await tester.tap(find.text('حجوزاتي'));
    await tester.tap(find.text('حسابي'));
    await tester.tap(find.text('دور على خدمة أو أخصائي...'));
    await tester.tap(find.text('حلاقة'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(requested, [
      BookingNavDestination.myBookings,
      BookingNavDestination.profile,
      BookingNavDestination.search,
      BookingNavDestination.search,
    ]);
    // The specialty tile carries its name so the host can pre-fill the
    // search; the other controls carry no query.
    expect(queries, [null, null, null, 'حلاقة']);
  });

  testWidgets('the promo CTA opens a bookable route, not a hardcoded id', (
    tester,
  ) async {
    await pumpHome(tester);
    expect(find.text('الكل'), findsNothing);
    await tester.tap(find.text('احجز دلوقتي'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The nearest venue's service list, so the banner can never land on a
    // service the server does not offer.
    expect(find.byType(BookingVenueScreen), findsOneWidget);
    expect(find.byType(BookingServiceScreen), findsNothing);
  });
}
