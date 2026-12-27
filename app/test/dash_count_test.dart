import 'package:banna_app/ui/dash/count.dart';
import 'package:flutter_test/flutter_test.dart';

/// The designer's table: Arabic picks the word from the number, so «٢
/// تطبيقات» is wrong and the dual never takes a digit.
void main() {
  test('apps: none, one, dual, a few, many', () {
    expect(dashCount(0, dashApps), 'لا توجد تطبيقات');
    expect(dashCount(1, dashApps), 'تطبيق واحد');
    expect(dashCount(2, dashApps), 'تطبيقان');
    expect(dashCount(5, dashApps), '٥ تطبيقات');
    expect(dashCount(10, dashApps), '١٠ تطبيقات');
    expect(dashCount(12, dashApps), '١٢ تطبيقًا');
  });

  test('the same five forms for features, screens and builds', () {
    expect(dashCount(2, dashFeatures), 'ميزتان');
    expect(dashCount(14, dashFeatures), '١٤ ميزة');
    expect(dashCount(1, dashScreens), 'شاشة واحدة');
    expect(dashCount(0, dashBuilds), 'لا توجد بيلدات');
    expect(dashCount(12, dashBuilds), '١٢ بيلد');
  });

  test('the dual and the singular carry no digit', () {
    for (final noun in [dashApps, dashFeatures, dashScreens, dashBuilds]) {
      expect(dashCount(2, noun).contains('٢'), isFalse);
      expect(dashCount(1, noun).contains('١'), isFalse);
    }
  });
}
