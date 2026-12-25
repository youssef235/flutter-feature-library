/// English agrees with a count of one on the loyalty screen.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('one point', () {
    AppMoney.apply(languageCode: 'en');
    final s = LoyaltyStrings.forAppLanguage;
    expect(s.cost('1'), '1 point');
    expect(s.cost('500'), '500 points');
    expect(s.pointsToNext('1', 'gold'), '1 point to the gold tier');
    expect(s.pointsToNext('280', 'gold'), '280 points to the gold tier');
  });
}
