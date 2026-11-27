import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AddressDto', () {
    test('parses the backend camelCase response', () {
      final dto = AddressDto.fromJson(const {
        'id': 3,
        'label': 'المنزل',
        'details': '١٢ شارع التحرير، الدور ٣',
        'isDefault': true,
      });
      expect(dto.address.id, 3);
      expect(dto.address.label, 'المنزل');
      expect(dto.address.details, '١٢ شارع التحرير، الدور ٣');
      expect(dto.address.isDefault, isTrue);
    });

    test('missing isDefault parses as false', () {
      final dto = AddressDto.fromJson(const {
        'id': 1,
        'label': 'الشغل',
        'details': 'برج ٢',
      });
      expect(dto.address.isDefault, isFalse);
    });

    test('request body carries no id or isDefault', () {
      const address = SavedAddress(
        id: 9,
        label: 'المنزل',
        details: 'تفاصيل',
        isDefault: true,
      );
      final json = AddressDto.of(address).toRequestJson();
      expect(json, {'label': 'المنزل', 'details': 'تفاصيل'});
      expect(AddressDto.of(address).toRequestJson(makeDefault: true), {
        'label': 'المنزل',
        'details': 'تفاصيل',
        'makeDefault': true,
      });
    });
  });
}
