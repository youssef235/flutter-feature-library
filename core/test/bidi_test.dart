import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a value sits in its own run', () {
    expect(Bidi.isolate('أسود'), '\u2068أسود\u2069');
    expect(Bidi.isolate(''), '');
  });

  test('every Arabic run of an English line is isolated', () {
    final line = Bidi.isolateArabicRuns('Order #1043 — مطعم الشرق');
    expect(line, 'Order #1043 — \u2068مطعم الشرق\u2069');
  });

  test('an English line with no Arabic is untouched', () {
    expect(Bidi.isolateArabicRuns('Order #1043'), 'Order #1043');
  });
}
