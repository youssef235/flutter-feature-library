/// A status the platform owns follows the app's language; the owner's content
/// does not.
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  test('a known status reads in English', () {
    AppMoney.apply(languageCode: 'en');
    expect(PlatformStatus.of('في الطريق'), 'On the way');
    expect(PlatformStatus.of('قيد التحضير'), 'Being prepared');
    expect(PlatformStatus.of('اتسلم'), 'Delivered');
    expect(PlatformStatus.of('ملغي'), 'Cancelled');
    expect(PlatformStatus.of('قيد المراجعة'), 'Under review');
  });

  test('an unknown status is left as the server sent it', () {
    AppMoney.apply(languageCode: 'en');
    expect(PlatformStatus.of('حاجة غريبة'), 'حاجة غريبة');
  });

  test('Arabic keeps the server word', () {
    AppMoney.reset();
    expect(PlatformStatus.of('في الطريق'), 'في الطريق');
    expect(PlatformStatus.of('Delivered'), 'Delivered');
  });
}
