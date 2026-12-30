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

    test('the فصحى sentence the server now sends reads in English', () {
      // Without its own entry the sentence falls through to word replacement
      // and comes back Arabic, which is what an English app must never show.
      expect(
        PlatformText.of('أهلًا، معك سارة من الدعم. كيف أساعدك؟'),
        'Hello, this is Sara from support. What can I help you with?',
      );
      expect(
        PlatformText.of('شكرًا لتواصلك معنا. سيرد عليك فريق الدعم خلال دقيقة.'),
        'Thank you for reaching out. The support team answers within a minute.',
      );
      expect(
        PlatformText.of('تم التسليم ١٢ نوفمبر'),
        'Delivered 12 November',
      );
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

    test('the platform\'s own inbox messages read in English', () {
      expect(PlatformText.of('طلبك بيتجهز'), 'Your order is being prepared');
      expect(
        PlatformText.of('طلبك خرج للتوصيل'),
        'Your order is out for delivery',
      );
      expect(
        PlatformText.of(
          'جهزنا طلبك وبيتجهز للشحن — التوصيل من ٢ لـ ٤ أيام عمل',
        ),
        'We packed your order and it is ready to ship — delivery in 2 to 4 '
        'working days',
      );
    });

    test('a whole message with an Arabic comma keeps its words', () {
      expect(
        PlatformText.of('الشحنة مع شركة التوصيل، وهتوصلك خلال يومين'),
        'The shipment is with the courier and reaches you in two days',
      );
    });

    test('a word the dictionary knows is not replaced inside a longer one', () {
      // «الشحن» lives inside «الشحنة»; the sentence must not be cut up.
      expect(PlatformText.of('الشحنة'), '\u2068الشحنة\u2069');
    });

    test('a coupon validity line reads in English', () {
      expect(
        PlatformText.of('صالح حتى الخميس ٢٧ نوفمبر'),
        'Valid until Thursday 27 November',
      );
      expect(
        PlatformText.of('صالح حتى نهاية الأسبوع'),
        'Valid until the end of the week',
      );
      expect(PlatformText.of('انتهى في ٢٠ نوفمبر'), 'Expired on 20 November');
    });

    test('the next available slot reads in English', () {
      expect(PlatformText.of('أقرب موعد ٤:٣٠ م'), 'Next available 4:30 PM');
      expect(PlatformText.of('أقرب موعد بكرة'), 'Next available Tomorrow');
    });

    test('a loyalty row reads in English and keeps the shop name', () {
      expect(PlatformText.of('العضوية الذهبية'), 'Gold membership');
      expect(
        PlatformText.of('طلب #١٠٤٣ — مطعم الشرق'),
        'Order #1043 — \u2068مطعم الشرق\u2069',
      );
      expect(
        PlatformText.of('استبدال: خصم ٢٥ ج.م'),
        'Redeemed: 25 EGP discount',
      );
      expect(PlatformText.of('تقييم طلب #١٠٣٩'), 'Rated order #1039');
    });

    test('a support agent reads in English, the shop brand stays', () {
      expect(
        PlatformText.of(
          'شكرًا لتواصلك معانا يا فندم. فريق دعم ستايل هب هيرد عليك خلال دقيقة.',
        ),
        'Thank you for reaching out. The \u2068ستايل هب\u2069 support team '
        'answers within a minute.',
      );
      expect(
        PlatformText.of(
          'أهلًا يا فندم، معاك سارة من الدعم. أقدر أساعدك في إيه؟',
        ),
        'Hello, this is Sara from support. What can I help you with?',
      );
    });

    test('the platform\'s notes on a booking read in English', () {
      expect(PlatformText.of('اتلغى قبل الموعد بيوم'), 'Canceled a day before');
      expect(PlatformText.of('تم إلغاء الحجز'), 'Booking canceled');
      expect(PlatformText.of('قيمته ★★★★★'), 'You rated it ★★★★★');
    });

    test('the owner\'s words pass through untouched', () {
      // The owner's words keep their own direction inside an English line.
      expect(PlatformText.of('صيدلية النور'), '\u2068صيدلية النور\u2069');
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

  group('the home banner and the clinic chips', () {
    setUp(() => AppMoney.apply(languageCode: 'en'));

    test('the promo banner reads English', () {
      expect(PlatformText.of('خصم ٢٥٪ على أول حجز'), '25% off your first booking');
      expect(PlatformText.of('للعملاء الجدد — على كل الخدمات'),
          'For new customers — on every service');
      expect(PlatformText.of('احجز الآن'), 'Book now');
    });

    test('a specialty chip reads English', () {
      expect(PlatformText.of('حلاقة'), 'Barber');
      expect(PlatformText.of('أسنان'), 'Dentist');
      expect(PlatformText.of('سبا'), 'Spa');
      expect(PlatformText.of('تدريب'), 'Training');
    });

    test('the shipping line keeps its estimate and reads English', () {
      expect(PlatformText.of('التوصيل خلال ٢-٣ أيام'), 'Delivery within 2-3 days');
    });
  });
}
