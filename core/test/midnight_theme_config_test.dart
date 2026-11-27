import 'package:app_core/app_core.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(MidnightThemeConfig.reset);

  test('no override leaves tints unchanged', () {
    expect(MidnightTint.amber.acc, MidnightTint.amberBase.acc);
  });

  test('theme config recolors every tint', () {
    MidnightThemeConfig.apply({
      'primaryColor': '#0D9488',
      'secondaryColor': '#4F46E5',
    });
    for (final t in [
      MidnightTint.amber,
      MidnightTint.sky,
      MidnightTint.violet,
      MidnightTint.platform,
    ]) {
      expect(t.acc, const Color(0xFF0D9488));
      expect(t.acc2, const Color(0xFF4F46E5));
    }
  });

  test('invalid hex is ignored', () {
    MidnightThemeConfig.apply({'primaryColor': 'nope', 'secondaryColor': ''});
    expect(MidnightTint.sky.acc, MidnightTint.skyBase.acc);
  });
}
