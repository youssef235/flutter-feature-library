/// English agrees with a count of one: «1 review», «2 reviews».
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('a count of one takes the singular noun', () {
    AppMoney.apply(languageCode: 'en');
    expect(AppMoney.oneCount('1 reviews'), '1 review');
    expect(AppMoney.oneCount('(1 reviews)'), '(1 review)');
    expect(AppMoney.oneCount('1 items'), '1 item');
    expect(AppMoney.oneCount('1 countries'), '1 country');
    expect(AppMoney.oneCount('1 points to the gold tier'), '1 point to the gold tier');
  });

  test('a count above one keeps the plural', () {
    AppMoney.apply(languageCode: 'en');
    expect(AppMoney.oneCount('2 reviews'), '2 reviews');
    expect(AppMoney.oneCount('11 reviews'), '11 reviews');
    expect(AppMoney.oneCount('(350 reviews)'), '(350 reviews)');
  });

  test('Arabic keeps its own template', () {
    AppMoney.reset();
    expect(AppMoney.oneCount('١ أصناف'), '١ أصناف');
  });
}
