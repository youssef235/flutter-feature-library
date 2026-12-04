import 'package:banna_app/payments_setup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The Paymob card checks the client's own keys and sends nothing. The save
/// button stays off until the backend is approved to store them.
void main() {
  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(900, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: PaymobSetupCard()),
        ),
      ),
    );
    await t.pump();
  }

  testWidgets('every field the client must provide is on the card', (
    t,
  ) async {
    await open(t);
    for (final k in [
      'paymob.secret',
      'paymob.public',
      'paymob.api',
      'paymob.integration',
      'paymob.hmac',
      'paymob.mode.test',
      'paymob.mode.live',
    ]) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    expect(find.textContaining('مش بتتحفظ'), findsOneWidget);
  });

  testWidgets('the save button is off and says why', (t) async {
    await open(t);
    final save = t.widget<FilledButton>(find.byKey(const Key('paymob.save')));
    expect(save.onPressed, isNull);
    expect(find.textContaining('مقفول'), findsOneWidget);
  });

  testWidgets('a test key in live mode is caught', (t) async {
    await open(t);
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_test_abc123');
    await t.tap(find.byKey(const Key('paymob.mode.live')));
    await t.pump();
    expect(find.byKey(const Key('paymob.secret.error')), findsOneWidget);
    expect(find.textContaining('مفتاح test والوضع live'), findsOneWidget);
  });

  testWidgets('a key without a mode prefix is caught', (t) async {
    await open(t);
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_abc');
    await t.pump();
    expect(find.textContaining('لازم يكون live أو test'), findsOneWidget);
  });

  testWidgets('integration ids must be numbers', (t) async {
    await open(t);
    await t.enterText(find.byKey(const Key('paymob.integration')), '12345,abc');
    await t.pump();
    expect(find.byKey(const Key('paymob.integration.error')), findsOneWidget);
    await t.enterText(find.byKey(const Key('paymob.integration')), '12345, 67890');
    await t.pump();
    expect(find.byKey(const Key('paymob.integration.error')), findsNothing);
  });

  testWidgets('a complete matching set is called ready, and no key leaves', (
    t,
  ) async {
    bool? ready;
    t.view.physicalSize = const Size(900, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PaymobSetupCard(onReady: (v) => ready = v),
          ),
        ),
      ),
    );
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_test_abc123');
    await t.enterText(find.byKey(const Key('paymob.public')), 'pk_test_abc123');
    await t.enterText(find.byKey(const Key('paymob.api')), 'apikey123');
    await t.enterText(find.byKey(const Key('paymob.integration')), '123456');
    await t.pump();
    expect(find.byKey(const Key('paymob.ready')), findsOneWidget);
    expect(ready, isTrue);
    // The key appears once: inside its own (obscured) field. The callback
    // only ever says ready or not, so there is no channel for a key to leave.
    expect(find.text('sk_test_abc123'), findsOneWidget);
  });
}
