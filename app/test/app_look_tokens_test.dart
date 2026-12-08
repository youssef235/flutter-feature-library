import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// The generated app's own look tokens: one font pick moves both families, and
/// one corner scale moves every app radius without touching Banna's locked
/// design layer.
void main() {
  tearDown(() {
    MidnightThemeConfig.reset();
    MidnightThemeConfig.radiusScale = 1;
    MidnightThemeConfig.displayFont = 'Alexandria';
    MidnightThemeConfig.textFont = 'IBMPlexSansArabic';
  });

  test('a font pick sets both families', () {
    MidnightLook.applyFont('cairo');
    expect(MidnightThemeConfig.displayFont, 'Cairo');
    expect(MidnightThemeConfig.textFont, 'Cairo');
  });

  test('an unknown or empty font leaves the defaults alone', () {
    MidnightLook.applyFont('nope');
    MidnightLook.applyFont('');
    MidnightLook.applyFont(null);
    expect(MidnightThemeConfig.displayFont, 'Alexandria');
    expect(MidnightThemeConfig.textFont, 'IBMPlexSansArabic');
  });

  test('the corner scale moves the app radii, not the platform layer', () {
    MidnightThemeConfig.radiusScale = 1;
    expect(MidnightAppRadius.card, MidnightRadius.card);
    MidnightLook.applyRadius('1.6');
    expect(MidnightAppRadius.card, closeTo(MidnightRadius.card * 1.6, 0.001));
    expect(MidnightAppRadius.x10, closeTo(MidnightRadius.x10 * 1.6, 0.001));
    // Banna's locked layer keeps its own numbers.
    expect(MidnightRadius.card, 14);
  });

  test('an unreadable corner scale keeps the design own rounding', () {
    MidnightLook.applyRadius('wide');
    expect(MidnightThemeConfig.radiusScale, 1);
  });
}
