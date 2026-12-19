/// The deposit step opens itself when a booking that chose the deposit is
/// confirmed, and stays shut for a booking that pays in full.
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/bookings_connector.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus bus;
  late FeatureContext ctx;
  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  });

  Future<(BookingPaymentFeature, List<String>)> run(
    WidgetTester tester, {
    required String choice,
    required int payNow,
    String? userId = 'u1',
    String bookingUserId = '',
  }) async {
    final payment = BookingPaymentFeature()..init(ctx);
    final pushed = <String>[];
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        onGenerateRoute: (s) {
          pushed.add(s.name ?? '');
          return MaterialPageRoute<void>(
            builder: (_) => const SizedBox.shrink(),
          );
        },
      ),
    );
    BookingsConnector(
      eventBus: bus,
      features: [payment],
      sessionUserId: () => userId,
      navigator: () => key.currentState,
    ).mount();
    bus.emit(
      BookingConfirmed(
        bookingId: 'bk-1',
        payNowEgp: payNow,
        paymentChoice: choice,
        remainingEgp: 90,
        userId: bookingUserId,
      ),
    );
    await tester.pump();
    pushed.remove('/');
    return (payment, pushed);
  }

  testWidgets('a deposit booking opens the deposit screen', (tester) async {
    final (payment, pushed) = await run(tester, choice: 'deposit', payNow: 30);
    expect(pushed, contains(BookingPaymentFeature.homeRoute));
    expect(payment.cubit.state.bookingNumber, 'bk-1');
    expect(payment.cubit.state.payNowEgp, 30);
    expect(payment.cubit.state.remainingEgp, 90);
  });

  testWidgets('a preview with no session pays as the booking customer', (
    tester,
  ) async {
    final (payment, pushed) = await run(
      tester,
      choice: 'deposit',
      payNow: 30,
      userId: null,
      bookingUserId: 'preview-customer',
    );
    expect(pushed, contains(BookingPaymentFeature.homeRoute));
    expect(payment.cubit.state.bookingNumber, 'bk-1');
  });

  testWidgets('a full-price booking never opens it', (tester) async {
    final (payment, pushed) = await run(tester, choice: 'full', payNow: 120);
    expect(pushed, isEmpty);
    expect(payment.cubit.state.bookingNumber, isEmpty);
  });

  testWidgets('a deposit of zero opens nothing', (tester) async {
    final (_, pushed) = await run(tester, choice: 'deposit', payNow: 0);
    expect(pushed, isEmpty);
  });

  testWidgets('no session and no booking customer opens nothing', (
    tester,
  ) async {
    final (_, pushed) = await run(
      tester,
      choice: 'deposit',
      payNow: 30,
      userId: null,
    );
    expect(pushed, isEmpty);
  });
}
