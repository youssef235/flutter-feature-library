import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Money is ours to format, so an English screen must never print it in
/// Arabic-Indic digits. The screen has to show a price at all, or the check
/// proves nothing.
final _money = RegExp(r'ج\.م|ر\.س|د\.إ|EGP|SAR|AED|\$');

void expectEnglishMoney(WidgetTester tester) {
  final arabicDigit = RegExp(r'[\u0660-\u0669]');
  final money = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
      .where(_money.hasMatch)
      .toList();
  expect(money, isNotEmpty, reason: 'no price on the screen to check');
  final offenders = money.where(arabicDigit.hasMatch).toList();
  expect(offenders, isEmpty, reason: 'Arabic digits in a price: $offenders');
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

  testWidgets('the confirm step speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; the flow used to answer in
    // Arabic whatever that choice said: the app bar, the section titles, the
    // payment options, the cancel note and the confirm button.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await start(tester);
    cubit.selectSlot('٦:٠٠');

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingConfirmScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
            strings: BookingFlowStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Confirm the booking'), findsWidgets);
    expectEnglishMoney(tester);
    expect(find.text('Booking details'), findsOneWidget);
    expect(find.text('Service'), findsOneWidget);
    for (final arabic in ['تأكيد الحجز', 'تفاصيل الحجز', 'الخدمة']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the slots step speaks the app language', (tester) async {
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await start(tester);

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingSlotsScreen(
            config: BookingFlowConfig(),
            userId: 'u1',
            strings: BookingFlowStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Pick a time'), findsOneWidget);
    expect(find.text('am'), findsWidgets);
    expect(find.text('Booked'), findsWidgets);
    for (final arabic in ['اختار الموعد', 'صباحًا', 'محجوز']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
