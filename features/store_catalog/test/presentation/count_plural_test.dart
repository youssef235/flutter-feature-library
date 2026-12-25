/// English agrees with a count of one on the store's counts.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('one review, one star, one result', () {
    AppMoney.apply(languageCode: 'en');
    final s = StoreCatalogStrings.forAppLanguage;
    expect(s.reviewCount('1'), '1 review');
    expect(s.ratingCount('1'), '(1 review)');
    expect(s.stars('1'), '1 star');
    expect(s.resultCount('1'), '1 result');
    expect(s.reviewCount('3'), '3 reviews');
    expect(s.resultCount('12'), '12 results');
  });
}
