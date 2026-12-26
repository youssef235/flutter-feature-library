import 'package:app_core/app_core.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingBranchesCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingBranchesCubit(
      repository: FakeBookingBranchesRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('config defaults and fromMap', () {
    expect(const BookingBranchesConfig().directionsEnabled, isTrue);
    expect(
      BookingBranchesConfig.fromMap(const {
        'directions_enabled': 'no',
      }).directionsEnabled,
      isFalse,
    );
    expect(
      () => BookingBranchesConfig.fromMap(const {'directions_enabled': 'x'}),
      throwsArgumentError,
    );
  });

  test('DTO maps the backend shape', () {
    final b = BranchesDto.fromJson({
      'branches': [
        {
          'id': 'b',
          'name': 'n',
          'address': 'a',
          'distanceKm': 1.2,
          'closesAt': '١١ م',
          'open': true,
          'mapX': 0.4,
          'mapY': 0.5,
        },
      ],
    });
    expect(b.single.distanceKm, 1.2);
  });

  test('load selects the nearest and select switches', () async {
    await cubit.load();
    expect(cubit.state.selected!.id, 'br-dokki');
    cubit.select('br-mohandessin');
    expect(cubit.state.selected!.address, '٢٤ ش جامعة الدول');
  });

  test('book and directions leave as events', () async {
    await cubit.load();
    final book = expectLater(
      eventBus.on<BookingBranchBookRequested>(),
      emits(isA<BookingBranchBookRequested>()),
    );
    cubit.requestBooking();
    await book;
    final dir = expectLater(
      eventBus.on<BookingBranchDirectionsRequested>(),
      emits(
        isA<BookingBranchDirectionsRequested>()
            .having((e) => e.address, 'address', cubit.state.selected!.address)
            .having((e) => e.lat, 'lat', cubit.state.selected!.lat)
            .having((e) => e.lon, 'lon', cubit.state.selected!.lon),
      ),
    );
    cubit.requestDirections();
    await dir;
  });

  testWidgets('bo1 shows the card and both buttons', (tester) async {
    await tester.runAsync(cubit.load);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingBranchesScreen(config: BookingBranchesConfig()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('الفروع على الخريطة'), findsOneWidget);
    // The name is on the branch's own row and again on the chosen card.
    expect(find.text('صالون إليجانس — فرع الدقي'), findsWidgets);
    expect(find.text('مفتوح'), findsWidgets);
    expect(find.text('احجز في هذا الفرع'), findsOneWidget);
    expect(find.text('الاتجاهات'), findsOneWidget);
    // The distance is a number the owner types in the dashboard; a branch row
    // shows it once there is one.
    expect(find.textContaining('يبعد'), findsWidgets);
    expect(find.textContaining('يقفل'), findsOneWidget);
    await tester.tap(find.byKey(const Key('branch_row_br-mohandessin')));
    await tester.pump();
    expect(find.text('صالون إليجانس — فرع المهندسين'), findsWidgets);
  });

  testWidgets('a branch with no address and no pin has no directions', (
    tester,
  ) async {
    final bare = BookingBranchesCubit(
      repository: _NoAddressRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(bare.load);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bare,
          child: const BookingBranchesScreen(config: BookingBranchesConfig()),
        ),
      ),
    );
    await tester.pump();

    // The map has no pin and the owner typed no address: a maps button would
    // open nothing, so it is not offered.
    expect(find.text('الاتجاهات'), findsNothing);
    expect(find.text('احجز في هذا الفرع'), findsOneWidget);
    expect(find.byKey(const Key('branches.map_note')), findsOneWidget);
  });

  testWidgets('directions off hides the button', (tester) async {
    await tester.runAsync(cubit.load);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingBranchesScreen(
            config: BookingBranchesConfig(directionsEnabled: false),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('الاتجاهات'), findsNothing);
  });

  testWidgets('no map: the branches read as a clean list', (tester) async {
    await tester.runAsync(cubit.load);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingBranchesScreen(
            config: BookingBranchesConfig(),
            mapEnabled: false,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('branches.list')), findsOneWidget);
    expect(find.text('صالون إليجانس — فرع الدقي'), findsWidgets);
    expect(find.text('صالون إليجانس — فرع المهندسين'), findsOneWidget);
    expect(find.textContaining('١٢ ش التحرير'), findsWidgets);
    expect(find.textContaining('يبعد'), findsWidgets);
    expect(find.byKey(const Key('branches.attribution')), findsNothing);
    await tester.tap(find.byKey(const Key('branch_row_br-mohandessin')));
    await tester.pump();
    expect(find.text('٢٤ ش جامعة الدول — يقفل ١٠ م'), findsOneWidget);
  });
}

/// One branch the owner never placed on the map and never gave an address.
class _NoAddressRepository implements BookingBranchesRepository {
  const _NoAddressRepository();

  @override
  Future<List<Branch>> list() async => const [
    Branch(
      id: 'br-bare',
      name: 'فرع من غير عنوان',
      address: '',
      distanceKm: 0,
      closesAt: '١١ م',
      open: true,
      mapX: 0,
      mapY: 0,
    ),
  ];
}
