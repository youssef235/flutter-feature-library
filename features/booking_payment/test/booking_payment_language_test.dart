import 'package:app_core/app_core.dart';
import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the deposit screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the bar, the booking line, both money
    // rows and the pay button.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bus = EventBus();
    addTearDown(bus.dispose);
    final feature = BookingPaymentFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    feature.loadFor(
      'preview-customer',
      bookingNumber: 'bk-1',
      payNowEgp: 30,
      remainingEgp: 90,
      serviceName: 'حلاقة + ذقن',
      specialistName: 'أ. كريم عادل',
      venueName: 'صالون إنجانس',
      dateLabel: 'جمعة ٢٧ نوفمبر',
      timeLabel: '٢:٠٠ م',
    );

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: feature.cubit,
          child: const BookingPaymentScreen(strings: BookingPaymentStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Pay the deposit'), findsOneWidget);
    expect(find.text('Deposit due now'), findsOneWidget);
    expect(find.text('Rest on arrival'), findsOneWidget);
    expect(find.text('Pay the deposit online'), findsOneWidget);
    for (final arabic in [
      'دفع العربون',
      'العربون المطلوب دلوقتي',
      'الباقي عند الوصول',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
