import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(AppMoney.reset);

  group('in an English app', () {
    setUp(() => AppMoney.apply(languageCode: 'en'));

    test('a delivery date line reads in English', () {
      expect(
        PlatformText.of('النهاردة — التوصيل المتوقع ٢٨ نوفمبر'),
        'Today — Expected delivery 28 November',
      );
    });

    test('a count of two takes the plural noun', () {
      expect(PlatformText.of('أمبارح — ٢ منتج'), 'Yesterday — 2 items');
    });

    test('a delivered line keeps its date', () {
      expect(PlatformText.of('اتسلم ١٢ نوفمبر'), 'Delivered 12 November');
    });

    test('a count of one takes the singular noun', () {
      expect(
        PlatformText.of('اتسلم ٢٨ أكتوبر — منتج واحد'),
        'Delivered 28 October — 1 item',
      );
    });

    test('a clock label reads as AM and PM', () {
      expect(PlatformText.of('النهاردة ١٠:٢٤ ص'), 'Today 10:24 AM');
      expect(PlatformText.of('امبارح، ٨:١٥ م'), 'Yesterday, 8:15 PM');
    });

    test('a weekday and a month both translate', () {
      expect(
        PlatformText.of('الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م'),
        'Tuesday 24 November, 10:27 PM',
      );
    });

    test('the owner\'s words pass through untouched', () {
      expect(PlatformText.of('صيدلية النور'), 'صيدلية النور');
      expect(PlatformText.of('Amoxicillin 500mg'), 'Amoxicillin 500mg');
    });
  });

  test('an Arabic app reads exactly what the server wrote', () {
    AppMoney.apply(languageCode: 'ar');
    expect(
      PlatformText.of('النهاردة — التوصيل المتوقع ٢٨ نوفمبر'),
      'النهاردة — التوصيل المتوقع ٢٨ نوفمبر',
    );
  });
}
