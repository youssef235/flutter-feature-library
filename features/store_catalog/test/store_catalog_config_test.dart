import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults match module.yaml (flash_sale_enabled: yes)', () {
    expect(const StoreCatalogConfig().flashSaleEnabled, isTrue);
    expect(const StoreCatalogConfig().reviewsEnabled, isTrue);
    expect(StoreCatalogConfig.fromMap(const {}).flashSaleEnabled, isTrue);
    expect(StoreCatalogConfig.fromMap(const {}).reviewsEnabled, isTrue);
    expect(
      StoreCatalogConfig.fromMap(const {
        'reviews_enabled': 'no',
      }).reviewsEnabled,
      isFalse,
    );
  });

  test('fromMap parses yes/no and rejects unknown values', () {
    expect(
      StoreCatalogConfig.fromMap(const {
        'flash_sale_enabled': 'no',
      }).flashSaleEnabled,
      isFalse,
    );
    expect(
      () => StoreCatalogConfig.fromMap(const {'flash_sale_enabled': 'maybe'}),
      throwsArgumentError,
    );
  });
}
