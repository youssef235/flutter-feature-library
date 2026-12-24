import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// One day only, so a test can pin the slots screen to the state it wants.
final class _OneDayRepository implements BookingFlowRepository {
  _OneDayRepository(this.day);

  final BookingDay day;

  @override
  Future<BookingAvailability> availability(String serviceId) async =>
      BookingAvailability(
        serviceId: serviceId,
        monthLabel: 'نوفمبر ٢٠٢٦',
        weekdays: const ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'],
        days: [day],
        closedNote: '',
      );

  @override
  Future<BookingSettings> settings() async => BookingSettings.defaults;

  @override
  Future<ConfirmedBooking> confirm(
    String userId, {
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
    required int durationMin,
    required int priceEgp,
    required String paymentChoice,
    String? startsAt,
  }) async => throw UnimplementedError();

  @override
  Future<void> reschedule(
    String userId, {
    required String bookingId,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
  }) async => throw UnimplementedError();
}

void main() {
  late EventBus eventBus;
  late BookingFlowCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Widget host(Widget child) => MaterialApp(
    home: BlocProvider.value(value: cubit, child: child),
  );

  Future<void> start(WidgetTester tester) => tester.runAsync(
    () => cubit.startFlow(
      serviceId: 'bsvc-haircut',
      packageName: 'حلاقة + ذقن',
      specialistName: 'كريم عادل',
      venueName: 'صالون إليجانس',
      durationMin: 45,
      priceEgp: 120,
    ),
  );

  testWidgets('b5 slots disables محجوز and selects a slot', (tester) async {
    await start(tester);
    await tester.pumpWidget(
      host(const BookingSlotsScreen(config: BookingFlowConfig(), userId: 'u1')),
    );
    await tester.pump();
    expect(find.text('صباحًا'), findsOneWidget);
    expect(find.text('مساءً'), findsOneWidget);
    expect(find.text('محجوز'), findsNWidgets(3));
    await tester.tap(find.text('٦:٠٠'));
    await tester.pump();
    expect(cubit.state.selectedTimeLabel, '٦:٠٠');
    expect(find.text('تأكيد الموعد'), findsOneWidget);
  });

  testWidgets('a deposit in an app with no online payment says where it is paid', (
    tester,
  ) async {
    await start(tester);
    cubit.selectSlot('٦:٠٠');
    await tester.pumpWidget(
      host(
        const BookingConfirmScreen(config: BookingFlowConfig(), userId: 'u1'),
      ),
    );
    await tester.pump();
    // The clinic template has no payment feature: the customer still owes the
    // deposit, and the app has to say they pay it at the venue instead of
    // leaving them on a screen that expects money they cannot send.
    expect(
      find.text('أكّد الحجز — العربون المطلوب ٣٠ ج.م (يتدفع في المكان)'),
      findsOneWidget,
    );
    await tester.tap(find.text('أكّد الحجز — العربون المطلوب ٣٠ ج.م (يتدفع في المكان)'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('booking.confirm.deposit_onsite')), findsOneWidget);
  });

  testWidgets('b6 confirm shows deposit and flips to success', (tester) async {
    await start(tester);
    cubit.selectSlot('٦:٠٠');
    await tester.pumpWidget(
      host(
        const BookingConfirmScreen(
          config: BookingFlowConfig(payOnlineEnabled: true),
          userId: 'u1',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('تفاصيل الحجز'), findsOneWidget);
    expect(find.text('عربون ٣٠ ج.م'), findsOneWidget);
    expect(find.text('أكّد الحجز — العربون المطلوب ٣٠ ج.م'), findsOneWidget);
    await tester.tap(find.text('أكّد الحجز — العربون المطلوب ٣٠ ج.م'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('تم تأكيد الحجز!'), findsOneWidget);
    // A night slot reads «مساءً» on the confirm screen and on the success
    // pane: the screen used to stamp «م» on every booking, so a morning
    // appointment read as evening.
    expect(find.textContaining('مساءً'), findsWidgets);
    expect(find.textContaining('صباحًا'), findsNothing);
  });

  testWidgets('b6 a morning slot reads صباحًا, never مساءً', (tester) async {
    await start(tester);
    cubit.selectSlot('١١:٠٠');
    await tester.pumpWidget(
      host(
        const BookingConfirmScreen(config: BookingFlowConfig(), userId: 'u1'),
      ),
    );
    await tester.pump();
    expect(cubit.state.selectedPeriod, 'morning');
    expect(find.textContaining('صباحًا'), findsWidgets);
    expect(find.textContaining('مساءً'), findsNothing);
  });

  testWidgets('server settings off leaves only ادفع في المكان', (tester) async {
    final noDeposit = BookingFlowCubit(
      repository: FakeBookingFlowRepository(
        settingsOverride: const BookingSettings(depositEnabled: false),
      ),
      eventBus: eventBus,
    );
    await tester.runAsync(
      () => noDeposit.startFlow(
        serviceId: 'bsvc-haircut',
        packageName: 'حلاقة + ذقن',
        specialistName: 'كريم عادل',
        venueName: 'صالون إليجانس',
        durationMin: 45,
        priceEgp: 120,
      ),
    );
    noDeposit.selectSlot('٦:٠٠');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: noDeposit,
          child: const BookingConfirmScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
    expect(noDeposit.state.paymentChoice, 'onsite');
    expect(find.text('ادفع في المكان'), findsOneWidget);
    expect(find.textContaining('عربون'), findsNothing);
    expect(find.text('أكّد الحجز — الدفع في المكان'), findsOneWidget);
  });

  testWidgets('deposit option off hides the choice', (tester) async {
    await start(tester);
    cubit.selectSlot('٦:٠٠');
    await tester.pumpWidget(
      host(
        const BookingConfirmScreen(
          config: BookingFlowConfig(depositOptionEnabled: false),
          userId: 'u1',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('الدفع المقدم (٢٥٪)'), findsNothing);
  });

  Future<void> slotsWithDay(WidgetTester tester, BookingDay day) async {
    final bus = EventBus();
    addTearDown(bus.dispose);
    final one = BookingFlowCubit(
      repository: _OneDayRepository(day),
      eventBus: bus,
    );
    await tester.runAsync(
      () => one.startFlow(
        serviceId: 'bsvc-haircut',
        packageName: 'حلاقة + ذقن',
        specialistName: 'كريم عادل',
        venueName: 'صالون إليجانس',
        durationMin: 45,
        priceEgp: 120,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: one,
          child: const BookingSlotsScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a day with every slot booked says so', (tester) async {
    await slotsWithDay(
      tester,
      const BookingDay(
        dateId: '2026-11-27',
        weekdayLabel: 'جمعة',
        dayNum: '٢٧',
        closed: false,
        availableCount: 0,
        slots: [
          BookingSlot(timeLabel: '٤:٠٠', period: 'night', available: false),
          BookingSlot(timeLabel: '٥:٠٠', period: 'night', available: false),
        ],
      ),
    );
    expect(find.byKey(const Key('no_slots_state')), findsOneWidget);
    expect(find.textContaining('كل المواعيد في اليوم ده محجوزة'), findsOneWidget);
    expect(find.text('تأكيد الموعد'), findsNothing);
  });

  testWidgets('a day with no slots at all says so', (tester) async {
    await slotsWithDay(
      tester,
      const BookingDay(
        dateId: '2026-11-27',
        weekdayLabel: 'جمعة',
        dayNum: '٢٧',
        closed: false,
        availableCount: 0,
        slots: [],
      ),
    );
    expect(find.byKey(const Key('no_slots_state')), findsOneWidget);
    expect(find.textContaining('مفيش مواعيد متاحة في اليوم ده'), findsOneWidget);
  });

  testWidgets('a closed day offers no slot even when the payload has some', (
    tester,
  ) async {
    // Measured live: Saturday read «المكان مقفول — إجازة أسبوعية» and still
    // offered ١٠:٠٠ / ١١:٠٠ / ١٢:٠٠ / ٤:٠٠, so a customer could book a shut day.
    await slotsWithDay(
      tester,
      const BookingDay(
        dateId: '2026-11-30',
        weekdayLabel: 'اثنين',
        dayNum: '٣٠',
        closed: true,
        availableCount: 4,
        slots: [
          BookingSlot(timeLabel: '١٠:٠٠', period: 'morning', available: true),
          BookingSlot(timeLabel: '١١:٠٠', period: 'morning', available: true),
        ],
      ),
    );
    expect(find.byKey(const Key('no_slots_state')), findsOneWidget);
    expect(find.textContaining('المكان مقفول في اليوم ده'), findsOneWidget);
    expect(find.textContaining('متاح'), findsNothing);
  });

  testWidgets('a closed day says the place is shut', (tester) async {
    await slotsWithDay(
      tester,
      const BookingDay(
        dateId: '2026-11-30',
        weekdayLabel: 'اثنين',
        dayNum: '٣٠',
        closed: true,
        availableCount: 0,
        slots: [],
      ),
    );
    expect(find.byKey(const Key('no_slots_state')), findsOneWidget);
    expect(find.textContaining('المكان مقفول في اليوم ده'), findsOneWidget);
  });
}
