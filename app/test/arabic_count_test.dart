import 'package:banna_app/pages/labels.dart';
import 'package:flutter_test/flutter_test.dart';

/// One rule for every counter: the noun agrees with the number the way
/// Arabic does it, so the phone and the desktop never disagree on the same
/// count.
void main() {
  test('screens: none, one, two, a few, many', () {
    expect(screensLabel(0), '0 شاشة');
    expect(screensLabel(1), 'شاشة واحدة');
    expect(screensLabel(2), 'شاشتان');
    expect(screensLabel(3), '3 شاشات');
    expect(screensLabel(10), '10 شاشات');
    expect(screensLabel(11), '11 شاشة');
    expect(screensLabel(24), '24 شاشة');
  });

  test('apps: none, one, two, a few, many', () {
    expect(appsLabel(0), '0 تطبيق');
    expect(appsLabel(1), 'تطبيق واحد');
    expect(appsLabel(2), 'تطبيقان');
    expect(appsLabel(3), '3 تطبيقات');
    expect(appsLabel(12), '12 تطبيق');
  });

  test('components: none, one, two, a few, many', () {
    expect(componentsLabel(0), '0 مكوّن');
    expect(componentsLabel(1), 'مكوّن واحد');
    expect(componentsLabel(2), 'مكوّنان');
    expect(componentsLabel(9), '9 مكوّنات');
    expect(componentsLabel(11), '11 مكوّن');
  });

  test('the dashboard tiles keep the count on its own line', () {
    expect(appsNoun(2), 'تطبيقان');
    expect(appsNoun(3), 'تطبيقات');
    expect(readyAppsNoun(0), 'تطبيق جاهز للتحميل');
    expect(readyAppsNoun(2), 'تطبيقان جاهزان للتحميل');
    expect(readyAppsNoun(4), 'تطبيقات جاهزة للتحميل');
    expect(startedAppsNoun(1), 'تطبيق واحد بدأ بناؤه');
    expect(usedComponentsNoun(6), 'مكوّنات مستخدمة');
  });

  test('every form uses Latin digits', () {
    expect(screensLabel(11).contains('١'), isFalse);
    expect(componentsLabel(25), startsWith('25'));
  });
}
