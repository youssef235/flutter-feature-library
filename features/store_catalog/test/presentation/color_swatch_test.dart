import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a colour name is read in either language', () {
    // The Arabic catalogue keeps its own words.
    expect(storeColorSwatch('أزرق'), const Color(0xFF0EA5E9));
    expect(storeColorSwatch('كحلي'), const Color(0xFF111827));
    // An English catalogue used to fall back to the grey default for all of
    // these.
    expect(storeColorSwatch('Navy'), const Color(0xFF111827));
    expect(storeColorSwatch('Red'), const Color(0xFFF43F5E));
    expect(storeColorSwatch('Sky blue'), const Color(0xFF0EA5E9));
    expect(storeColorSwatch('Brown'), const Color(0xFF92400E));
    // A Latin word is a whole word: «Blueberry» is not the colour blue.
    expect(storeColorSwatch('Blueberry'), const Color(0xFF64748B));
    expect(storeColorSwatch('One size'), const Color(0xFF64748B));
  });
}
