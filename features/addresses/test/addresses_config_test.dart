import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AddressesConfig', () {
    test('defaults match module.yaml: max_addresses unlimited', () {
      const config = AddressesConfig();
      expect(config.maxAddresses, isNull);
    });

    test('fromMap parses every declared option', () {
      expect(AddressesConfig.fromMap(const {}).maxAddresses, isNull);
      expect(
        AddressesConfig.fromMap(const {
          'max_addresses': 'unlimited',
        }).maxAddresses,
        isNull,
      );
      expect(
        AddressesConfig.fromMap(const {'max_addresses': '5'}).maxAddresses,
        5,
      );
      expect(
        AddressesConfig.fromMap(const {'max_addresses': '10'}).maxAddresses,
        10,
      );
    });

    test('fromMap rejects unknown values', () {
      expect(
        () => AddressesConfig.fromMap(const {'max_addresses': '7'}),
        throwsArgumentError,
      );
    });
  });
}
