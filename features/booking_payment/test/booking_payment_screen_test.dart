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
}
