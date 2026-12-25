// A walk through a built app, driven by widget finders instead of screen
// coordinates: a tap lands on the control the code names, so a slow emulator
// or a field that moved cannot turn a working flow into a red run.
//
//   flutter test integration_test/template_walk_test.dart -d emulator-5554 \
//     --dart-define=API_BASE_URL=... --dart-define=BANNA_APP_ID=... \
//     --dart-define=WALK_EMAIL=... --dart-define=WALK_PASSWORD=... \
//     --dart-define=WALK_FLOW=clinic
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:banna_app/main_generated.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('WALK_EMAIL');
  const password = String.fromEnvironment('WALK_PASSWORD');
  const flow = String.fromEnvironment('WALK_FLOW', defaultValue: 'clinic');
  // The app's currency, so a run can prove the setting reaches the screen and
  // not only the build's dart-defines.
  const currency = String.fromEnvironment('WALK_CURRENCY', defaultValue: 'EGP');
  // Seconds to hold on the screen that shows the currency, so a screenshot
  // taken while the walk runs catches it.
  const hold = int.fromEnvironment('WALK_HOLD', defaultValue: 0);

  /// Keeps the screen still long enough for the runner to photograph it.
  Future<void> holdForShot(WidgetTester tester) async {
    if (hold <= 0) return;
    for (var i = 0; i < hold * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('sign in, then walk the $flow app', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    Finder keyPrefix(String prefix, String what) => find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith(prefix),
          description: what,
        );


    final identifier = find.byKey(const Key('auth.identifier'));
    expect(identifier, findsOneWidget,
        reason: 'the sign-in screen should show the identifier field');
    await tester.enterText(identifier, email);
    await tester.pumpAndSettle();

    final pass = find.byKey(const Key('auth.password'));
    expect(pass, findsOneWidget,
        reason: 'the sign-in screen should show the password field');
    await tester.enterText(pass, password);
    await tester.pumpAndSettle();

    // The button by its key, never by its words: this screen's submit says
    // "دخول" while its heading says "تسجيل الدخول", so tapping the last match
    // of the heading's words pressed a plain Text and the app was never asked
    // to sign in at all (run 51592272165 failed exactly that way).
    final signIn = find.byKey(const Key('auth.submit'));
    expect(signIn, findsOneWidget,
        reason: 'the sign-in screen should show its submit button');
    await tester.tap(signIn);
    await tester.pump();

    // The round trip is a real request to the backend, so wait for the screen
    // to change instead of assuming one pump is enough.
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(seconds: 1));
      if (find.textContaining('أهلًا بعودتك').evaluate().isEmpty) break;
    }
    if (find.textContaining('أهلًا بعودتك').evaluate().isNotEmpty) {
      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((s) => s.trim().isNotEmpty)
          .toList();
      fail('still on the sign-in screen after pressing the sign-in button. '
          'The screen says: $shown');
    }
    final home =
        flow == 'pharmacy' ? find.textContaining('طلباتي') : find.textContaining('مواعيدي');
    expect(home, findsWidgets,
        reason: 'after sign-in the $flow app should show its own tabs');

    if (flow == 'pharmacy') {
      // ---- product -> cart -> checkout -> order ----
      final card = keyPrefix('store_card.', 'product on the pharmacy home');
      expect(card, findsWidgets,
          reason: 'the pharmacy home should list products. ${await texts(tester)}');
      await tester.tap(card.first);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Put it in the cart first: opening the cart without this reads
      // «سلتك فاضية» (run 51618173581).
      final add = find.byKey(const Key('store_product.add'));
      expect(add, findsOneWidget,
          reason: 'the product screen should offer «أضف للسلة». ${await texts(tester)}');
      await tester.tap(add);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      if (currency == 'SAR') {
        final sar = find.textContaining('ر.س');
        expect(sar, findsWidgets,
            reason: 'the product price should read ر.س in an app set to SAR. ${await texts(tester)}');
        final prices = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .where((t) => t.contains('ر.س'))
            .toList();
        // ignore: avoid_print
        print('SAR prices on screen: $prices');
        await holdForShot(tester);
      }

      final cartBtn = find.byKey(const Key('store_product.cart'));
      expect(cartBtn, findsOneWidget,
          reason: 'the product screen should offer the cart. ${await texts(tester)}');
      await tester.tap(cartBtn);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final checkout = find.text('إتمام الشراء');
      expect(checkout, findsWidgets,
          reason: 'the cart should offer «إتمام الشراء». ${await texts(tester)}');
      await tester.tap(checkout.last);
      await tester.pumpAndSettle(const Duration(seconds: 6));

      // The city first: delivery has no price without it.
      final changeCity = find.byKey(const Key('checkout.change-city'));
      if (changeCity.evaluate().isNotEmpty) {
        await tester.tap(changeCity);
        await tester.pumpAndSettle(const Duration(seconds: 4));
        final city = keyPrefix('checkout.city.', 'city in the picker');
        expect(city, findsWidgets,
            reason: 'the city picker should list a city. ${await texts(tester)}');
        await tester.tap(city.first);
        await tester.pumpAndSettle(const Duration(seconds: 4));
      }

      // Then the address the courier reads. It is not a field on the checkout
      // itself: the screen says «مفيش عنوان لسه — دوس تغيير» and the server
      // answers «اكتب عنوان الشحن الأول» until one is saved, so open the sheet
      // when the field is not already on screen.
      var address = find.byKey(const Key('checkout.address-field'));
      if (address.evaluate().isEmpty) {
        final changeAddress = find.byKey(const Key('checkout.change-address'));
        if (changeAddress.evaluate().isNotEmpty) {
          await tester.tap(changeAddress.first);
          await tester.pumpAndSettle(const Duration(seconds: 4));
          address = find.byKey(const Key('checkout.address-field'));
        }
      }
      expect(address, findsWidgets,
          reason: 'checkout should offer a way to write the address. ${await texts(tester)}');
      await tester.enterText(address.first, 'شارع الهرم ١٢، الجيزة');
      await tester.pumpAndSettle();
      final save = find.byKey(const Key('checkout.address-save'));
      expect(save, findsWidgets,
          reason: 'the address sheet should have a save button. ${await texts(tester)}');
      await tester.tap(save.first);
      await tester.pumpAndSettle(const Duration(seconds: 4));

      final confirm = find.textContaining('تأكيد الطلب');
      expect(confirm, findsWidgets,
          reason: 'checkout should offer «تأكيد الطلب». ${await texts(tester)}');
      await tester.tap(confirm.first);
      await tester.pumpAndSettle(const Duration(seconds: 12));

      // The order is placed and the app asks how it is paid. Cash on delivery
      // needs no gateway, so its «ادفع» confirms on the spot (run
      // 51629690354 stopped here, on «ادفع ١٢٠ ج.م»).
      final pay = find.byKey(const Key('payment.pay'));
      if (pay.evaluate().isNotEmpty) {
        await tester.tap(pay.first);
        await tester.pumpAndSettle(const Duration(seconds: 12));
      }

      // The app's own words for a placed order.
      expect(find.textContaining('طلبك اتأكد'), findsWidgets,
          reason: 'the pharmacy should confirm the order. ${await texts(tester)}');

      // And the order has to be in «طلباتي», where the prescription is
      // uploaded: that is the pharmacy's whole point.
      final shop = find.text('متابعة التسوق');
      if (shop.evaluate().isNotEmpty) {
        await tester.tap(shop.first);
        await tester.pumpAndSettle(const Duration(seconds: 5));
      }
      final ordersTab = find.text('طلباتي');
      expect(ordersTab, findsWidgets,
          reason: 'the pharmacy should have a «طلباتي» tab. ${await texts(tester)}');
      await tester.tap(ordersTab.last);
      await tester.pumpAndSettle(const Duration(seconds: 8));
      final prescription = keyPrefix('orders.prescription.upload.', 'prescription upload');
      expect(prescription, findsWidgets,
          reason: 'the new order should offer to upload its prescription in «طلباتي». ${await texts(tester)}');
      // And the button has to open the upload screen, not sit there.
      await tester.tap(prescription.first);
      await tester.pumpAndSettle(const Duration(seconds: 6));
      final pick = find.byKey(const Key('prescription.pick'));
      expect(pick, findsWidgets,
          reason: 'the prescription button should open the upload screen. ${await texts(tester)}');
      return;
    }

    if (flow != 'clinic') return;

    // ---- home -> venue -> service -> time -> confirm -> my bookings ----
    // Each hop is found by a key the app itself carries, so a failure names the
    // screen it stopped on instead of a pixel.

    // A cold start can take longer than a fixed settle: the home asks the
    // backend for its catalog and an emulator can be slow to answer, so wait
    // for the widget itself instead of assuming it is there.
    Future<void> waitFor(Finder target, String what) async {
      for (var i = 0; i < 80; i++) {
        if (target.evaluate().isNotEmpty) return;
        await tester.pump(const Duration(milliseconds: 500));
      }
      fail('no $what after 40s on screen. ${await texts(tester)}');
    }

    Future<void> tapFirst(String prefix, String what) async {
      final target = keyPrefix(prefix, what);
      await waitFor(target, what);
      await tester.tap(target.first);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }

    await tapFirst('venue_card_', 'venue on the home screen');

    // A price on the venue screen has to be written in the app's own currency.
    if (currency == 'SAR') {
      final sar = find.textContaining('ر.س');
      expect(sar, findsWidgets,
          reason: 'prices should read ر.س in an app set to SAR. ${await texts(tester)}');
      // The prices are on screen now: hold here so the runner can photograph
      // them, and say which words the picture should show.
      final prices = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((t) => t.contains('ر.س'))
          .toList();
      // ignore: avoid_print
      print('SAR prices on screen: $prices');
      await holdForShot(tester);
    }
    await tapFirst('venue_service_', 'service on the venue screen');

    final chooseTime = find.text('اختار الموعد');
    expect(chooseTime, findsOneWidget,
        reason: 'the service screen should offer «اختار الموعد». ${await texts(tester)}');
    await tester.tap(chooseTime);
    await tester.pumpAndSettle(const Duration(seconds: 6));

    // A closed day shows no times, and a taken time does nothing when pressed:
    // the app only offers «تأكيد الموعد» once a free time is chosen. So walk the
    // days and their times until that button appears, instead of assuming the
    // first of either is free.
    final days = keyPrefix('booking_flow.day.', 'day on the times screen');
    expect(days, findsWidgets,
        reason: 'no day to pick. ${await texts(tester)}');
    var picked = false;
    for (var d = 0; d < days.evaluate().length && !picked; d++) {
      await tester.tap(days.at(d));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      final slots = keyPrefix('booking_flow.slot.', 'time');
      for (var s = 0; s < slots.evaluate().length && !picked; s++) {
        await tester.tap(slots.at(s));
        await tester.pumpAndSettle(const Duration(seconds: 2));
        picked = find.text('تأكيد الموعد').evaluate().isNotEmpty;
      }
    }
    expect(picked, isTrue,
        reason: 'no free time could be chosen on any day. ${await texts(tester)}');

    final confirmSlot = find.text('تأكيد الموعد');
    expect(confirmSlot, findsOneWidget,
        reason: 'the times screen should offer «تأكيد الموعد». ${await texts(tester)}');
    await tester.tap(confirmSlot);
    await tester.pumpAndSettle(const Duration(seconds: 6));

    final confirmBooking = find.textContaining('أكّد الحجز');
    expect(confirmBooking, findsOneWidget,
        reason: 'the confirm screen should offer «أكّد الحجز». ${await texts(tester)}');
    await tester.tap(confirmBooking);
    await tester.pumpAndSettle(const Duration(seconds: 12));

    expect(find.textContaining('تم تأكيد الحجز'), findsWidgets,
        reason: 'the app should confirm the booking. ${await texts(tester)}');

    // Back to the app's own tabs, then the booking has to be in «مواعيدي».
    await tester.tap(find.text('تمام').last);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    await tester.tap(find.text('مواعيدي').last);
    await tester.pumpAndSettle(const Duration(seconds: 8));

    final booked = keyPrefix('bookings.card.tile.', 'booking card');
    expect(booked, findsWidgets,
        reason: 'the booking just made should be listed in «مواعيدي». ${await texts(tester)}');
  });
}

/// Every word on screen, so a failed run says what the person would have seen.
Future<String> texts(WidgetTester tester) async {
  await tester.pump();
  final shown = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .where((s) => s.trim().isNotEmpty)
      .toList();
  return 'The screen says: $shown';
}
