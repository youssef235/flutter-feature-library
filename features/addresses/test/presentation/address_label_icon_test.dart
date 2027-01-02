import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('an address label is read in either language', () {
    expect(addressLabelIcon('المنزل'), Icons.home_outlined);
    expect(addressLabelIcon('Home'), Icons.home_outlined);
    expect(addressLabelIcon('Work'), Icons.work_outline);
    expect(addressLabelIcon('المكتب'), Icons.location_on_outlined);
    expect(addressLabelIcon('Beach house'), Icons.home_outlined);
    // «household» is not a house: a Latin word is a whole word.
    expect(addressLabelIcon('Household'), Icons.location_on_outlined);
  });
}
