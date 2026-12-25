/// A count of one takes the singular noun: «1 item», not «1 items».
library;

import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('the orders list count is singular for one', () {
    AppMoney.apply(languageCode: 'en');
    final s = OrdersStrings.forAppLanguage;
    expect(s.itemsCountValue('1'), '1 item');
    expect(s.itemsCountValue('3'), '3 items');
  });

  test('the Arabic count of one reads as one item', () {
    AppMoney.reset();
    final s = OrdersStrings.forAppLanguage;
    expect(s.itemsCountValue('1'), 'صنف واحد');
  });
}
