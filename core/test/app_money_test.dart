import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(AppMoney.reset);
  tearDown(AppMoney.reset);

  test('the defaults are today\'s money: EGP with Arabic-Indic digits', () {
    expect(AppMoney.currency.code, 'EGP');
    expect(AppMoney.language.code, 'ar-EG');
    expect(AppMoney.amount(1499), '١٬٤٩٩');
    expect(AppMoney.price(1499), '١٬٤٩٩ ج.م');
    expect(AppMoney.count(1240), '١٬٢٤٠');
    expect(AppMoney.digits('2026'), '٢٠٢٦');
  });

  test('a currency change keeps the numerals the language prints', () {
    AppMoney.apply(currencyCode: 'SAR');
    expect(AppMoney.price(1499), '١٬٤٩٩ ر.س');
    AppMoney.apply(currencyCode: 'AED');
    expect(AppMoney.price(250), '٢٥٠ د.إ');
  });

  test('a dollar price keeps its cents and reads before the amount', () {
    AppMoney.apply(currencyCode: 'USD', languageCode: 'en');
    expect(AppMoney.price(19.99), r'$19.99');
    expect(AppMoney.price(1499), r'$1,499.00');
    expect(AppMoney.amount(1499), '1,499.00');
    expect(AppMoney.count(1240), '1,240');
    expect(AppMoney.digits('2026'), '2026');
  });

  test('an unknown or missing setting falls back to the default', () {
    AppMoney.apply(currencyCode: 'XXX', languageCode: 'fr');
    expect(AppMoney.currency.code, 'EGP');
    expect(AppMoney.language.code, 'ar-EG');
    AppMoney.apply();
    expect(AppMoney.currency.code, 'EGP');
    expect(AppMoney.price(85), '٨٥ ج.م');
  });

  test('a currency with decimals shows them only when it has them', () {
    AppMoney.apply(currencyCode: 'SAR');
    expect(AppMoney.price(19.5), '٢٠ ر.س');
    AppMoney.apply(currencyCode: 'USD', languageCode: 'en');
    expect(AppMoney.price(19.5), r'$19.50');
  });

  test('negative amounts group without losing the sign', () {
    AppMoney.apply(currencyCode: 'USD', languageCode: 'en');
    expect(AppMoney.amount(-1499), '-1,499.00');
    AppMoney.reset();
    expect(AppMoney.amount(-1499), '-١٬٤٩٩');
  });

  test('Arabic and English are the same numerals, two scripts', () {
    AppMoney.apply(currencyCode: 'SAR', languageCode: 'ar');
    expect(AppMoney.price(1499), '١٬٤٩٩ ر.س');
    expect(AppMoney.language.locale, 'ar');
  });

  test('the currency symbol follows the app language', () {
    // «ج.م» inside an English screen is two Arabic letters on a Latin page.
    addTearDown(AppMoney.reset);

    AppMoney.reset();
    expect(AppMoney.price(1499), '١٬٤٩٩ ج.م');

    AppMoney.apply(languageCode: 'en');
    expect(AppMoney.price(1499), '1,499 EGP');

    AppMoney.apply(currencyCode: 'SAR', languageCode: 'en');
    expect(AppMoney.price(1499), '1,499 SAR');

    AppMoney.apply(currencyCode: 'SAR', languageCode: 'ar');
    expect(AppMoney.price(1499), '١٬٤٩٩ ر.س');
  });

  test(
    'a size the server writes in Arabic digits follows the app language',
    () {
      // The product page printed the server's «٤٢» on an English screen.
      addTearDown(AppMoney.reset);

      AppMoney.reset();
      expect(AppMoney.normalizeDigits('٤٢'), '٤٢');

      AppMoney.apply(languageCode: 'en');
      expect(AppMoney.normalizeDigits('٤٢'), '42');
      expect(AppMoney.normalizeDigits('EU ٤٣'), 'EU 43');
    },
  );

  test('a code keeps Latin digits in both languages', () {
    // An order number, a tracking number, a coupon code: the customer reads
    // it out and types it somewhere else, so it cannot change shape.
    addTearDown(AppMoney.reset);

    AppMoney.reset();
    expect(AppMoney.code('٤٤٧٨٢١٩٣٠'), '447821930');
    expect(AppMoney.code('SO-٢٨٤١'), 'SO-2841');
    expect(AppMoney.code('SO-2841'), 'SO-2841');

    AppMoney.apply(languageCode: 'en');
    expect(AppMoney.code('٤٤٧٨٢١٩٣٠'), '447821930');
    expect(AppMoney.code('SO-٢٨٤١'), 'SO-2841');
  });

  test('an Arabic app shows server text exactly as the server wrote it', () {
    // The server may write a code inside a sentence; the Arabic app does not
    // re-typeset it, and the English app only reads Arabic-Indic as Latin.
    addTearDown(AppMoney.reset);

    AppMoney.reset();
    expect(AppMoney.serverText('شحنة الطلب SO-2841'), 'شحنة الطلب SO-2841');
    expect(AppMoney.serverText('خلال ٨ دقايق'), 'خلال ٨ دقايق');

    AppMoney.apply(languageCode: 'en');
    expect(AppMoney.serverText('شحنة الطلب SO-2841'), 'شحنة الطلب SO-2841');
    expect(AppMoney.serverText('خلال ٨ دقايق'), 'خلال 8 دقايق');
  });

  test('server text keeps its words and takes the app digits', () {
    // The owner's reward titles carry numbers; a number is not a word.
    addTearDown(AppMoney.reset);

    AppMoney.reset();
    expect(AppMoney.serverText('خصم ٧٥ ج على طلبك'), 'خصم ٧٥ ج على طلبك');

    AppMoney.apply(languageCode: 'en');
    expect(AppMoney.serverText('خصم ٧٥ ج على طلبك'), 'خصم 75 ج على طلبك');
    expect(
      AppMoney.serverText('طلب ١٠٤٣ — مطعم الشرق'),
      'طلب 1043 — مطعم الشرق',
    );
  });

  test('every currency the dashboard offers is one the app can render', () {
    // The list is the dashboard's order, and the backend refuses anything
    // outside it: a code here that the backend does not build (or the other
    // way round) is a setting an owner can pick and never see.
    expect(
      [for (final c in AppCurrency.all) c.code],
      [
        'EGP',
        'SAR',
        'AED',
        'KWD',
        'QAR',
        'BHD',
        'OMR',
        'JOD',
        'USD',
        'EUR',
        'GBP',
        'TRY',
      ],
    );
    for (final c in AppCurrency.all) {
      expect(AppCurrency.byCode(c.code).code, c.code, reason: c.code);
      // Lower case is the same currency, because a settings value is typed.
      expect(
        AppCurrency.byCode(c.code.toLowerCase()).code,
        c.code,
        reason: c.code,
      );
    }
  });

  test('the picker offers only the four the deployed backend builds', () {
    // The dashboard deploys ahead of the backend. A code the live build does
    // not accept would preview in its own symbol and build in EGP, so the
    // picker offers the four the live backend takes and the other eight come
    // back with the deploy that accepts them.
    expect(
      [for (final c in AppCurrency.selectable) c.code],
      ['EGP', 'SAR', 'AED', 'USD'],
    );
    for (final c in AppCurrency.selectable) {
      // Still a real currency: the preview link and the stored setting read
      // the full list, and this list may only narrow what is offered.
      expect(AppCurrency.all, contains(c), reason: c.code);
      expect(AppCurrency.byCode(c.code).code, c.code, reason: c.code);
    }
  });

  test('a currency with three decimals keeps its thousandths', () {
    // The Kuwaiti dinar is written in thousandths: two decimals would round
    // a real price. The dinar, the Bahraini and Omani riyal and the Jordanian
    // dinar are the four.
    for (final code in ['KWD', 'BHD', 'OMR', 'JOD']) {
      expect(AppCurrency.byCode(code).decimals, 3, reason: code);
    }
    AppMoney.apply(currencyCode: 'KWD');
    expect(AppMoney.amount(1.5), '١.٥٠٠');
    expect(AppMoney.price(1.5), '١.٥٠٠ د.ك');
    AppMoney.apply(currencyCode: 'BHD', languageCode: 'en');
    expect(AppMoney.price(12.25), '12.250 BHD');
    // Two-decimal currencies are untouched by that.
    expect(AppCurrency.byCode('QAR').decimals, 2);
  });

  test('a symbol that reads before the amount does so in both languages', () {
    AppMoney.apply(currencyCode: 'EUR', languageCode: 'en');
    expect(AppMoney.price(19.99), '€19.99');
    expect(AppMoney.price(1499), '€1,499.00');
    AppMoney.apply(currencyCode: 'GBP', languageCode: 'en');
    expect(AppMoney.price(19.99), '£19.99');
    // The lira keeps its symbol after the amount, like the Arabic ones.
    AppMoney.apply(currencyCode: 'TRY');
    expect(AppMoney.price(19.99), '١٩.٩٩ ₺');
  });
}
