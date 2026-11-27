import 'package:app_core/app_core.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('b4 calendar shows the month and the CTA', (tester) async {
    await start(tester);
    await tester.pumpWidget(
      host(
        const BookingCalendarScreen(config: BookingFlowConfig(), userId: 'u1'),
      ),
    );
    await tester.pump();
    expect(find.text('نوفمبر ٢٠٢٦'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('اليوم المختار'), findsOneWidget);
    expect(find.text('٦ فترات'), findsOneWidget);
    expect(find.textContaining('اختار الفترة'), findsOneWidget);
    expect(
      find.text('يوم السبت ٣٠ الصالون مقفول — إجازة أسبوعية'),
      findsOneWidget,
    );
  });

  testWidgets('b5 slots disables محجوز and selects a slot', (tester) async {
    await start(tester);
    await tester.pumpWidget(
      host(const BookingSlotsScreen(config: BookingFlowConfig(), userId: 'u1')),
    );
    await tester.pump();
    expect(find.text('الصبح'), findsOneWidget);
    expect(find.text('بليل'), findsOneWidget);
    expect(find.text('محجوز'), findsNWidgets(3));
    await tester.tap(find.text('٦:٠٠'));
    await tester.pump();
    expect(cubit.state.selectedTimeLabel, '٦:٠٠');
    expect(find.text('تأكيد الموعد'), findsOneWidget);
  });

  testWidgets('b6 confirm shows deposit and flips to success', (tester) async {
    await start(tester);
    cubit.selectSlot('٦:٠٠');
    await tester.pumpWidget(
      host(
        const BookingConfirmScreen(config: BookingFlowConfig(), userId: 'u1'),
      ),
    );
    await tester.pump();
    expect(find.text('تفاصيل الحجز'), findsOneWidget);
    expect(find.text('عربون ٣٠ ج'), findsOneWidget);
    expect(find.text('أكّد الحجز — العربون المطلوب ٣٠ ج'), findsOneWidget);
    await tester.tap(find.text('أكّد الحجز — العربون المطلوب ٣٠ ج'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('تم تأكيد الحجز!'), findsOneWidget);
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
}
