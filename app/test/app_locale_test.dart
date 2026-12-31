/// Material's own words follow the app's language.
///
/// The locale the app runs in decides the back button's label, a picker's
/// month names and every other word Flutter itself supplies. It used to
/// default to Arabic whatever the app's language was, so an English app
/// showed «رجوع» on every screen it could go back from (31 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('an English app runs in English', () {
    AppMoney.apply(languageCode: 'en');
    expect(appLocale(null), const Locale('en'));
  });

  test('an Arabic app still runs in Arabic', () {
    AppMoney.reset();
    expect(appLocale(null), const Locale('ar'));
  });

  test('the owner\'s own pick wins', () {
    AppMoney.apply(languageCode: 'en');
    expect(appLocale(const Locale('ar')), const Locale('ar'));
  });
}
