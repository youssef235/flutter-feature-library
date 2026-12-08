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
      emits(isA<BookingBranchDirectionsRequested>()),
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
    expect(find.text('صالون إليجانس — فرع الدقي'), findsOneWidget);
    expect(find.text('مفتوح'), findsOneWidget);
    expect(find.text('احجز في الفرع ده'), findsOneWidget);
    expect(find.text('الاتجاهات'), findsOneWidget);
    // The distance is a number the owner types in the dashboard, not one the
    // server computes, so the screen does not show it until it is computed.
    expect(find.textContaining('يبعد'), findsNothing);
    expect(find.textContaining('يقفل'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pin_br-mohandessin')));
    await tester.pump();
    expect(find.text('صالون إليجانس — فرع المهندسين'), findsOneWidget);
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
}
