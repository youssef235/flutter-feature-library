import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = BookingCatalogConfig();
    expect(config.promoEnabled, isTrue);
    expect(BookingCatalogConfig.defaults.promoEnabled, isTrue);
  });

  test('fromMap parses the module.yaml value strings', () {
    expect(
      BookingCatalogConfig.fromMap(const {}),
      const BookingCatalogConfig(),
    );
    expect(
      BookingCatalogConfig.fromMap(const {'promo_enabled': 'no'}),
      const BookingCatalogConfig(promoEnabled: false),
    );
    expect(
      () => BookingCatalogConfig.fromMap(const {'promo_enabled': 'maybe'}),
      throwsArgumentError,
    );
  });
}
