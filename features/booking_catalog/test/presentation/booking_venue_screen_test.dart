import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Repo implements BookingCatalogRepository {
  _Repo({this.venue, this.failWith});
  final _inner = FakeBookingCatalogRepository();
  final BookingVenueDetail? venue;
  final BookingCatalogException? failWith;
  int calls = 0;
  final asked = <String>[];

  @override
  Future<BookingHome> home() => _inner.home();

  @override
  Future<BookingServiceDetail> serviceDetail(String id) =>
      _inner.serviceDetail(id);

  @override
  Future<BookingSpecialist> specialist(String id) => _inner.specialist(id);

  @override
  Future<BookingVenueDetail> venueDetail(String venueId) async {
    calls++;
    asked.add(venueId);
    if (failWith != null && calls == 1) throw failWith!;
    return venue ?? await _inner.venueDetail(venueId);
  }
}

const _bare = BookingVenueDetail(
  id: 'v-x',
  name: 'مكان بسيط',
  tags: 'حلاقة',
  distanceKm: 0,
  priceFrom: 0,
  nextSlotLabel: '',
  services: [],
  specialists: [],
);

void main() {
  late EventBus bus;
  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  Future<_Repo> pump(WidgetTester tester, _Repo repo, String id) async {
    final cubit = BookingCatalogCubit(repository: repo, eventBus: bus);
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingVenueScreen(),
        ),
      ),
    );
    await tester.runAsync(() => cubit.openVenue(id));
    await tester.pump();
    return repo;
  }

  testWidgets('shows the venue with its services and specialists', (
    tester,
  ) async {
    final repo = await pump(tester, _Repo(), 'bvn-elegance');
    expect(repo.asked, ['bvn-elegance']);
    expect(find.text('قصّة شعر'), findsOneWidget);
    expect(find.text('أ. كريم عادل'), findsOneWidget);
    expect(find.byKey(const Key('venue_empty')), findsNothing);
    // Not in the data, so not shown.
    expect(find.byKey(const Key('venue_rating')), findsNothing);
    expect(find.byKey(const Key('venue_description')), findsNothing);
    expect(find.textContaining('المعادي'), findsNothing);
  });

  testWidgets('a venue with no services shows empty states, not a crash', (
    tester,
  ) async {
    await pump(tester, _Repo(), 'bvn-smilecare');
    expect(find.byKey(const Key('venue_empty')), findsNWidgets(2));
    expect(find.text('عيادة سمايل كير'), findsWidgets);
  });

  testWidgets('area, rating and description appear when present', (
    tester,
  ) async {
    await pump(
      tester,
      _Repo(
        venue: const BookingVenueDetail(
          id: 'v1',
          name: 'صالون',
          tags: 'حلاقة',
          distanceKm: 1.2,
          priceFrom: 80,
          nextSlotLabel: 'اليوم',
          area: 'المعادي',
          rating: 4.7,
          description: 'وصف المكان',
          services: [],
          specialists: [],
        ),
      ),
      'v1',
    );
    expect(find.byKey(const Key('venue_rating')), findsOneWidget);
    expect(find.byKey(const Key('venue_description')), findsOneWidget);
    expect(find.textContaining('المعادي'), findsOneWidget);
  });

  testWidgets('a bare venue (no optional data) renders', (tester) async {
    await pump(tester, _Repo(venue: _bare), 'v-x');
    expect(find.text('مكان بسيط'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('404 shows an Arabic message and retry reloads', (tester) async {
    final repo = await pump(
      tester,
      _Repo(
        failWith: const BookingCatalogException(
          'not_found',
          'هذا المكان غير موجود أو أُزيل.',
        ),
      ),
      'bvn-elegance',
    );
    expect(find.text('هذا المكان غير موجود أو أُزيل.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('error-retry')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.calls, 2);
    expect(find.text('قصّة شعر'), findsOneWidget);
  });
}
