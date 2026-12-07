import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/payments_setup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The Paymob card on the owner's account: checks the keys, saves them on the
/// server, shows only the last four back, and never erases a saved key.
void main() {
  late MemoryAppsApi api;
  late AppsStore store;

  setUp(() {
    api = MemoryAppsApi();
    store = AppsStore.memory(api: api);
    store.bindUser('u-1');
  });

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(900, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: PaymobSetupCard(store: store)),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('every field the owner must provide is on the card', (t) async {
    await open(t);
    for (final k in [
      'paymob.secret',
      'paymob.public',
      'paymob.integration',
      'paymob.hmac',
      'paymob.mode.test',
      'paymob.mode.live',
    ]) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    expect(find.byKey(const Key('paymob.api')), findsNothing);
    // The server's own state, not "no keys": the gateway is wired while the
    // owner has saved nothing yet.
    expect(find.byKey(const Key('paymob.server')), findsOneWidget);
    expect(find.textContaining('السيرفر مربوط ببوابة الدفع'), findsOneWidget);
    expect(find.textContaining('ناقص:'), findsOneWidget);
    expect(find.textContaining('مفيش مفاتيح'), findsNothing);
  });

  testWidgets('save is off until something is typed, then on', (t) async {
    await open(t);
    FilledButton save() =>
        t.widget<FilledButton>(find.byKey(const Key('paymob.save')));
    expect(save().onPressed, isNull);
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_test_abc123');
    await t.pump();
    expect(save().onPressed, isNotNull);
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
    await t.enterText(
      find.byKey(const Key('paymob.integration')),
      '12345, 67890',
    );
    await t.pump();
    expect(find.byKey(const Key('paymob.integration.error')), findsNothing);
  });

  testWidgets('saving sends the keys and shows only the last four', (t) async {
    await open(t);
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_test_abc123');
    await t.enterText(find.byKey(const Key('paymob.public')), 'pk_test_abc123');
    await t.enterText(find.byKey(const Key('paymob.integration')), '123456');
    await t.pump();
    await t.tap(find.byKey(const Key('paymob.save')));
    await t.pumpAndSettle();

    expect(api.paymobSaves.single['secretKey'], 'sk_test_abc123');
    expect(api.paymobSaves.single['mode'], 'test');
    expect(find.byKey(const Key('paymob.saved')), findsOneWidget);
    expect(find.textContaining('•••• c123'), findsWidgets);
    // The full key is gone from the screen once saved.
    expect(find.text('sk_test_abc123'), findsNothing);
  });

  testWidgets('an empty field keeps the saved key', (t) async {
    await open(t);
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_live_4321');
    await t.tap(find.byKey(const Key('paymob.mode.live')));
    await t.pump();
    await t.tap(find.byKey(const Key('paymob.save')));
    await t.pumpAndSettle();

    // Now save only an integration id: the secret must go out as null.
    await t.enterText(find.byKey(const Key('paymob.integration')), '999888');
    await t.pump();
    await t.tap(find.byKey(const Key('paymob.save')));
    await t.pumpAndSettle();
    expect(api.paymobSaves.last['secretKey'], isNull);
    expect(api.paymob.secretKeyLast4, '4321');
    expect(find.textContaining('•••• 4321'), findsWidgets);
  });

  testWidgets('a save that fails says so and keeps the typed keys', (t) async {
    api.failNext['savePaymobSettings'] = const ApiException('الشبكة وقعت');
    await open(t);
    await t.enterText(find.byKey(const Key('paymob.secret')), 'sk_test_abc123');
    await t.pump();
    await t.tap(find.byKey(const Key('paymob.save')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('paymob.error')), findsOneWidget);
    expect(find.text('sk_test_abc123'), findsOneWidget);
  });
}
