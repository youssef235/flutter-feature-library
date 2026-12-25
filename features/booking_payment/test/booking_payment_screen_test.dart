/// The deposit screen is one card: what the booking is for, the figure, the
/// rest on arrival, and the action - with the app's own Arabic digits.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the card carries the booking, the figures and the action', (
    tester,
  ) async {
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
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: feature.cubit,
          child: const BookingPaymentScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('حلاقة + ذقن'), findsOneWidget);
    expect(find.text('صالون إنجانس'), findsOneWidget);
    expect(find.text('٣٠ ج.م'), findsOneWidget);
    expect(find.text('٩٠ ج.م'), findsOneWidget);
    expect(find.text('ادفع العربون أونلاين'), findsOneWidget);
  });

  testWidgets('an English app prints the figures in Latin digits', (
    tester,
  ) async {
    // The screen wrote its own Arabic-Indic digits and its own currency, so an
    // English app still read «٣٠ ج.م». The figures and the currency's name
    // both come from AppMoney now.
    addTearDown(AppMoney.reset);
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bus = EventBus();
    addTearDown(bus.dispose);
    final feature = BookingPaymentFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    feature.loadFor('preview-customer', bookingNumber: '1043', payNowEgp: 30);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: feature.cubit,
          child: const BookingPaymentScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('30 EGP'), findsOneWidget);
    expect(find.text('٣٠ ج.م'), findsNothing);
  });

  testWidgets('the screen carries a way back', (tester) async {
    final bus = EventBus();
    addTearDown(bus.dispose);
    final feature = BookingPaymentFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    feature.loadFor('u1', bookingNumber: 'bk-1', payNowEgp: 30);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: feature.cubit,
                      child: const BookingPaymentScreen(),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a paid deposit offers the list of bookings', (tester) async {
    final bus = EventBus();
    addTearDown(bus.dispose);
    final done = <BookingDepositDone>[];
    bus.on<BookingDepositDone>().listen(done.add);
    final feature = BookingPaymentFeature(
      repository: FakeBookingPaymentRepository(
        amountMinor: 3000,
        paysAfter: Duration.zero,
      ),
    )..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    feature.cubit.loadFor(
      'u1',
      bookingNumber: 'bk-1',
      payNowEgp: 30,
      serviceName: 'حلاقة + ذقن',
      venueName: 'صالون إنجانس',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: feature.cubit,
          child: const BookingPaymentScreen(),
        ),
      ),
    );
    await tester.tap(find.text('ادفع العربون أونلاين'));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 3));
    }
    expect(find.text('شوف حجوزاتي'), findsOneWidget);
    expect(find.text('ضبط التذكير'), findsOneWidget);
    // Paying must not wipe the booking the screen is about.
    expect(find.text('حلاقة + ذقن'), findsOneWidget);
    expect(find.text('صالون إنجانس'), findsOneWidget);
    await tester.tap(find.text('شوف حجوزاتي'));
    await tester.pump();
    expect(done.single.bookingNumber, 'bk-1');
  });
}
