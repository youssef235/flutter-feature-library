/// A shop's own name inside a platform sentence keeps its own direction.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('an Arabic product name is isolated inside an English sentence', () {
    AppMoney.apply(languageCode: 'en');
    final s = StoreCatalogStrings.forAppLanguage;
    final line = s.addToCartTotal('أحذية رياضية', '500 EGP');
    expect(line, contains('\u2068أحذية رياضية\u2069'));
    expect(line, contains('500 EGP'));
  });

  test('an Arabic name inside an Arabic sentence is left alone', () {
    AppMoney.apply(languageCode: 'ar');
    final s = StoreCatalogStrings.forAppLanguage;
    expect(
      s.addToCartTotal('أحذية رياضية', '٥٠٠ ج.م'),
      isNot(contains('\u2068')),
    );
  });

  test('a Latin name inside an Arabic sentence is isolated', () {
    AppMoney.apply(languageCode: 'ar');
    final s = StoreCatalogStrings.forAppLanguage;
    expect(
      s.addToCartTotal('Nike Air', '٥٠٠ ج.م'),
      contains('\u2068Nike Air\u2069'),
    );
  });
}
