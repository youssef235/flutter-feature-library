/// A count of one takes the singular noun.
///
/// The tracking screen read «مقاس 42 — بنفسجي — 1 items»: the template had one
/// form. English needs «1 item».
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('an English count of one is singular', () {
    AppMoney.apply(languageCode: 'en');
    final s = StoreOrdersStrings.forAppLanguage;
    expect(s.pieces('1'), '1 item');
    expect(s.pieces('2'), '2 items');
  });

  test('an Arabic count of one reads as one piece', () {
    AppMoney.reset();
    final s = StoreOrdersStrings.forAppLanguage;
    expect(s.pieces('1'), 'قطعة واحدة');
    expect(s.pieces('٤'), '٤ قطع');
  });
}
