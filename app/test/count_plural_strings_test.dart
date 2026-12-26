/// The catalogues' counts agree with English: one takes the singular noun.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('every count of one reads in the singular in English', () {
    AppMoney.apply(languageCode: 'en');
    expect(AuthStrings.forAppLanguage.countries('1'), '1 country');
    expect(AuthStrings.forAppLanguage.countries('184'), '184 countries');
    expect(MyBookingsStrings.forAppLanguage.hours('1'), '1 hour');
    expect(MyBookingsStrings.forAppLanguage.minutes('1'), '1 minute');
    expect(BookingFlowStrings.forAppLanguage.minutes('1'), '1 minute');
    expect(BookingCatalogStrings.forAppLanguage.reviewsCount('1'), '(1 review)');
    expect(BookingCatalogStrings.forAppLanguage.years('1'), '1 year');
    expect(BookingCatalogStrings.forAppLanguage.minutes('1'), '1 minute');
    expect(CatalogStrings.forAppLanguage.calories('1'), '1 calorie');
    expect(StoreCatalogStrings.forAppLanguage.soldTimes('1'), 'Sold 1 time');
    expect(StorePaymentStrings.forAppLanguage.months('1'), '1 month');
    expect(StorePaymentStrings.forAppLanguage.months('6'), '6 months');
  });

  test('Arabic keeps its own template', () {
    AppMoney.reset();
    expect(AuthStrings.forAppLanguage.countries('١٨٤'), '١٨٤ دولة');
  });
}
