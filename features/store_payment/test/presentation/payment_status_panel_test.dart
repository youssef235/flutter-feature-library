import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  PaymentIntentPhase phase, {
  String? error,
  VoidCallback? onRetry,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: PaymentStatusPanel(phase: phase, error: error, onRetry: onRetry),
    ),
  ),
);

void main() {
  testWidgets('waiting says the payment is being confirmed', (t) async {
    await _pump(t, PaymentIntentPhase.waiting);
    expect(find.text('جاري الدفع'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('payment-retry')), findsNothing);
  });

  testWidgets('paid is a success with no retry', (t) async {
    await _pump(t, PaymentIntentPhase.paid);
    expect(find.text('تم الدفع بنجاح'), findsOneWidget);
    expect(find.byKey(const Key('payment-retry')), findsNothing);
  });

  testWidgets('failed shows the message and a retry button', (t) async {
    var retried = 0;
    await _pump(
      t,
      PaymentIntentPhase.failed,
      error: 'البوابة رفضت',
      onRetry: () => retried++,
    );
    expect(find.text('الدفع ما تمّش'), findsOneWidget);
    expect(find.byKey(const Key('payment-status-error')), findsOneWidget);
    await t.tap(find.byKey(const Key('payment-retry')));
    expect(retried, 1);
  });

  testWidgets('canceled is not an error', (t) async {
    await _pump(t, PaymentIntentPhase.canceled);
    expect(find.text('اتلغى الدفع'), findsOneWidget);
    expect(find.byKey(const Key('payment-status-error')), findsNothing);
    expect(find.byKey(const Key('payment-retry')), findsOneWidget);
  });

  testWidgets('a timed out wait points at the orders list', (t) async {
    await _pump(t, PaymentIntentPhase.timedOut);
    expect(find.textContaining('هتظهر في الطلبات'), findsOneWidget);
  });

  testWidgets('a failed start offers a retry instead of a blank state',
      (t) async {
    await _pump(
      t,
      PaymentIntentPhase.none,
      error: 'خدمة الدفع مش متاحة دلوقتي',
      onRetry: () {},
    );
    expect(find.text('الدفع ما اتعملش'), findsOneWidget);
    expect(find.textContaining('مفيش مبلغ اتخصم'), findsOneWidget);
    expect(find.byKey(const Key('payment-retry')), findsOneWidget);
  });

  testWidgets('every phase renders without an exception', (t) async {
    for (final phase in PaymentIntentPhase.values) {
      await _pump(t, phase);
      expect(t.takeException(), isNull, reason: '$phase');
    }
  });
}
