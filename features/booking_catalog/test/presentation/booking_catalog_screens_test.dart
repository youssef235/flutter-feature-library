import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Widget host(
    Widget child, {
    BookingCatalogConfig config = const BookingCatalogConfig(),
  }) {
    return MaterialApp(
      home: BlocProvider.value(value: cubit, child: child),
    );
  }

  testWidgets('the greeting uses the signed-in name', (tester) async {
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      host(
        BookingHomeScreen(
          config: const BookingCatalogConfig(),
          userName: ValueNotifier<String?>('منى أحمد'),
          clock: () => DateTime(2026, 12, 7, 9),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('صباح الخير يا منى'), findsOneWidget);
    expect(find.text('م'), findsOneWidget);
  });

  testWidgets('an empty home shows a message, not blank sections', (
    tester,
  ) async {
    final empty = BookingCatalogCubit(
      repository: _EmptyHomeRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => empty.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: empty,
          child: const BookingHomeScreen(config: BookingCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('أخصائيين مميزين'), findsNothing);
    expect(find.text('قريب منك'), findsNothing);
    expect(
      find.text('لسه مفيش خدمات متاحة هنا. ارجع تاني قريب.'),
      findsOneWidget,
    );
  });

  testWidgets('the home renders the design sections', (tester) async {
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      // The greeting reads the clock; pin it to a morning so the expected
      // word is fixed rather than depending on when the suite runs.
      host(
        BookingHomeScreen(
          config: const BookingCatalogConfig(),
          clock: () => DateTime(2026, 12, 7, 9),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('صباح الخير'), findsOneWidget);
    expect(find.text('محتاج تحجز إيه النهاردة؟'), findsOneWidget);
    expect(find.text('دور على خدمة أو أخصائي...'), findsOneWidget);
    expect(find.text('خصم ٢٥٪ على أول حجز'), findsOneWidget);
    expect(find.text('احجز دلوقتي'), findsOneWidget);
    expect(find.text('التخصصات'), findsOneWidget);
    expect(find.text('حلاقة'), findsOneWidget);
    expect(find.text('تدريب'), findsOneWidget);
    expect(find.text('أخصائيين مميزين'), findsOneWidget);
    expect(find.text('أ. كريم عادل'), findsOneWidget);
    expect(find.text('كابتن سيف'), findsOneWidget);
    // The قريب منك section sits below the fold: scroll to build it.
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('قريب منك'), findsOneWidget);
    expect(find.text('صالون إليجانس'), findsOneWidget);
    expect(find.text('عيادة سمايل كير'), findsOneWidget);
    expect(find.textContaining('أقرب موعد'), findsNWidgets(2));
    expect(find.text('الرئيسية'), findsOneWidget);
  });

  testWidgets('promo_enabled: no hides the banner', (tester) async {
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      host(
        const BookingHomeScreen(
          config: BookingCatalogConfig(promoEnabled: false),
        ),
        config: const BookingCatalogConfig(promoEnabled: false),
      ),
    );
    await tester.pump();

    expect(find.text('خصم ٢٥٪ على أول حجز'), findsNothing);
    expect(find.text('التخصصات'), findsOneWidget);
  });

  testWidgets('the service detail renders packages and the footer', (
    tester,
  ) async {
    await tester.runAsync(() => cubit.openService('bsvc-haircut'));
    await tester.pumpWidget(host(const BookingServiceScreen()));
    await tester.pump();

    expect(find.text('حلاقة شعر + تحديد ذقن'), findsOneWidget);
    expect(find.text('صالون إليجانس — الدقي'), findsOneWidget);
    expect(find.textContaining('٤.٩'), findsWidgets);
    expect(find.text('اختار الباقة'), findsOneWidget);
    expect(find.text('حلاقة عادية'), findsOneWidget);
    expect(find.text('حلاقة + ذقن'), findsOneWidget);
    expect(find.text('الباقة الكاملة'), findsOneWidget);
    expect(find.text('١٢٠ ج.م'), findsWidgets);
    // A package is chosen on entry, so the footer prices that package and
    // does not claim it is the cheapest: «يبدأ من» belongs to the no-choice
    // case, where the number really is the service's lowest price.
    expect(find.text('سعر الباقة'), findsOneWidget);
    expect(find.text('يبدأ من'), findsNothing);
    expect(find.text('اختار الموعد'), findsOneWidget);
  });

  testWidgets('the specialist profile renders stats, services and '
      'reviews', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openSpecialist('bsp-karem'));
    await tester.pumpWidget(host(const BookingSpecialistScreen()));
    await tester.pump();

    expect(find.text('ملف الأخصائي'), findsOneWidget);
    expect(find.text('أ. كريم عادل'), findsOneWidget);
    expect(find.text('حلاقة رجالي — صالون إليجانس'), findsOneWidget);
    expect(find.text('٤.٩'), findsOneWidget);
    expect(find.text('٨ سنين'), findsOneWidget);
    expect(find.text('٢٫٤ ألف'), findsOneWidget);
    expect(find.text('٩٨٪'), findsOneWidget);
    expect(find.text('خدماته'), findsOneWidget);
    expect(find.textContaining('آخر التقييمات'), findsOneWidget);
    // Measured live: the title carried «الكل (٣٢٠)» for every specialist —
    // a literal in the screen, not the server's count, with no screen to open.
    expect(find.textContaining('٣٢٠'), findsNothing);
    expect(find.textContaining('الكل ('), findsNothing);
    expect(find.text('محمد هشام'), findsOneWidget);
    expect(find.text('طارق فؤاد'), findsOneWidget);
    expect(find.text('احجز مع كريم'), findsOneWidget);
  });

  testWidgets('a specialist without services hides the booking CTA instead '
      'of showing a dead button', (tester) async {
    final noServices = BookingCatalogCubit(
      repository: _NoServicesRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => noServices.openSpecialist('bsp-none'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: noServices,
          child: const BookingSpecialistScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('ملف الأخصائي'), findsOneWidget);
    expect(find.textContaining('احجز مع'), findsNothing);
  });
  testWidgets('a service the backend sends without area, rating or '
      'description still opens', (tester) async {
    final bare = BookingCatalogCubit(
      repository: _BareServiceRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => bare.openService('bsvc-bare'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bare,
          child: const BookingServiceScreen(),
        ),
      ),
    );
    await tester.pump();

    // The name stands alone: no dangling dash, no invented rating, no empty
    // description card. A hard cast on these nulls used to throw the screen
    // back onto the demo data.
    expect(find.text('صالون بلا وصف'), findsOneWidget);
    expect(find.text('حلاقة بلا بيانات'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    expect(find.text('اختار الباقة'), findsOneWidget);
  });
}

class _BareServiceRepository implements BookingCatalogRepository {
  final _fake = FakeBookingCatalogRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => Function.apply(
    // ignore: avoid_dynamic_calls
    (_fake as dynamic).noSuchMethod,
    [invocation],
  );

  @override
  Future<BookingServiceDetail> serviceDetail(String serviceId) async {
    return const BookingServiceDetail(
      id: 'bsvc-bare',
      venueId: 'bvn-bare',
      title: 'حلاقة بلا بيانات',
      venueName: 'صالون بلا وصف',
      durationMin: 30,
      distanceKm: 1.0,
      priceFrom: 100,
      packages: [],
    );
  }
}

class _NoServicesRepository implements BookingCatalogRepository {
  final _fake = FakeBookingCatalogRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => Function.apply(
    // ignore: avoid_dynamic_calls
    (_fake as dynamic).noSuchMethod,
    [invocation],
  );

  @override
  Future<BookingSpecialist> specialist(String specialistId) async {
    return const BookingSpecialist(
      id: 'bsp-none',
      name: 'أ. بلا خدمات',
      title: 'حلاقة',
      venueName: 'صالون إليجانس',
      rating: 4.5,
      yearsExperience: 3,
      bookingsLabel: '١٠٠',
      commitmentPct: 90,
      services: [],
      reviews: [],
    );
  }
}

class _EmptyHomeRepository implements BookingCatalogRepository {
  final _fake = FakeBookingCatalogRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => Function.apply(
    // ignore: avoid_dynamic_calls
    (_fake as dynamic).noSuchMethod,
    [invocation],
  );

  @override
  Future<BookingHome> home() async {
    final h = await _fake.home();
    return BookingHome(
      specialties: h.specialties,
      featuredSpecialists: const [],
      nearbyVenues: const [],
      promo: h.promo,
    );
  }
}
