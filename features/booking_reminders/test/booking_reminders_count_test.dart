/// The reminders count agrees with English: only one is singular.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('English has a singular for one and a plural above it', () {
    AppMoney.apply(languageCode: 'en');
    final s = BookingRemindersStrings.forAppLanguage;
    expect(s.count(1), '1 reminder');
    expect(s.count(2), '2 reminders');
    expect(s.count(5), '5 reminders');
  });

  test('Arabic keeps one word for one and two', () {
    AppMoney.reset();
    final s = BookingRemindersStrings.forAppLanguage;
    expect(s.count(2), '٢ تذكير');
    expect(s.count(3), '٣ تذكيرات');
  });
}
