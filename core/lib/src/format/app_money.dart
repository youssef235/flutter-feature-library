/// How one app writes money and numbers.
///
/// The app's currency and language are per-app settings its owner picks in
/// the dashboard. The platform passes them into the build, so every screen
/// reads one style instead of each feature hard-coding "ج.م" and
/// Arabic-Indic digits. Defaults are today's behaviour (EGP, Egyptian
/// Arabic), so an app built before the setting existed renders exactly as
/// it did.
library;

/// One currency as an app shows it: the code the backend stores, the symbol
/// the screens print, and how many decimals a price really has.
class AppCurrency {
  const AppCurrency({
    required this.code,
    required this.symbol,
    required this.englishSymbol,
    required this.decimals,
    this.symbolBefore = false,
  });

  /// The stored value, and the one the dashboard sends.
  final String code;

  /// What a price looks like on screen, in the app's own script.
  final String symbol;

  /// The same currency in a Latin app: «EGP» where Arabic prints «ج.م».
  final String englishSymbol;

  /// The symbol this screen prints, in the app's own language.
  String get shownSymbol => AppMoney.language.isArabic ? symbol : englishSymbol;

  /// 0 for currencies whose prices are whole numbers, 2 where cents exist.
  final int decimals;

  /// "$19.99" reads before the amount; "١٬٤٩٩ ج.م" reads after it.
  final bool symbolBefore;

  static const egp = AppCurrency(
    code: 'EGP',
    symbol: 'ج.م',
    englishSymbol: 'EGP',
    decimals: 0,
  );
  static const sar = AppCurrency(
    code: 'SAR',
    symbol: 'ر.س',
    englishSymbol: 'SAR',
    decimals: 0,
  );
  static const aed = AppCurrency(
    code: 'AED',
    symbol: 'د.إ',
    englishSymbol: 'AED',
    decimals: 0,
  );
  // The Gulf currencies whose dinar and riyal carry three decimals: prices
  // there are written in thousandths, and two would round a real amount.
  static const kwd = AppCurrency(
    code: 'KWD',
    symbol: 'د.ك',
    englishSymbol: 'KWD',
    decimals: 3,
  );
  static const qar = AppCurrency(
    code: 'QAR',
    symbol: 'ر.ق',
    englishSymbol: 'QAR',
    decimals: 2,
  );
  static const bhd = AppCurrency(
    code: 'BHD',
    symbol: 'د.ب',
    englishSymbol: 'BHD',
    decimals: 3,
  );
  static const omr = AppCurrency(
    code: 'OMR',
    symbol: 'ر.ع',
    englishSymbol: 'OMR',
    decimals: 3,
  );
  static const jod = AppCurrency(
    code: 'JOD',
    symbol: 'د.أ',
    englishSymbol: 'JOD',
    decimals: 3,
  );
  static const usd = AppCurrency(
    code: 'USD',
    symbol: r'$',
    englishSymbol: r'$',
    decimals: 2,
    symbolBefore: true,
  );
  static const eur = AppCurrency(
    code: 'EUR',
    symbol: '€',
    englishSymbol: '€',
    decimals: 2,
    symbolBefore: true,
  );
  static const gbp = AppCurrency(
    code: 'GBP',
    symbol: '£',
    englishSymbol: '£',
    decimals: 2,
    symbolBefore: true,
  );
  static const tryLira = AppCurrency(
    code: 'TRY',
    symbol: '₺',
    englishSymbol: '₺',
    decimals: 2,
  );

  /// Every currency an owner can pick, in the dashboard's order.
  static const all = <AppCurrency>[
    egp,
    sar,
    aed,
    kwd,
    qar,
    bhd,
    omr,
    jod,
    usd,
    eur,
    gbp,
    tryLira,
  ];

  /// The currencies the picker offers right now: the four the deployed
  /// backend builds. The other eight are defined above and stay in [all] so
  /// a settings value or a preview link keeps working; they return to the
  /// picker with the backend deploy that accepts them (#149). Offering one
  /// before that would preview in its own symbol and build in EGP.
  static const selectable = <AppCurrency>[egp, sar, aed, usd];

  /// The currency for [code], or EGP when the code is empty or unknown: an
  /// app never loses its prices because a setting went missing.
  static AppCurrency byCode(String? code) {
    final wanted = (code ?? '').trim().toUpperCase();
    for (final currency in all) {
      if (currency.code == wanted) return currency;
    }
    return egp;
  }
}

/// The app's language: which numerals it prints and which way it reads.
///
/// A language here is the app's default for every customer. English draws
/// every screen from the same translation catalogues the Arabic screens read,
/// so the dashboard offers it as a choice like any other.
enum AppLanguage {
  arabicEgypt('ar-EG', 'العربية (مصر)', 'ar', true),
  arabicStandard('ar', 'العربية (فصحى)', 'ar', true),
  english('en', 'English', 'en', false);

  const AppLanguage(this.code, this.label, this.locale, this.isArabic);

  /// The stored value, and the one the dashboard sends.
  final String code;

  /// The name the dashboard shows.
  final String label;

  /// The Flutter locale this language runs in.
  final String locale;

  final bool isArabic;

  /// The language for [code], or Egyptian Arabic when it is empty or
  /// unknown.
  static AppLanguage byCode(String? code) {
    final wanted = (code ?? '').trim();
    for (final language in values) {
      if (language.code.toLowerCase() == wanted.toLowerCase()) return language;
    }
    return arabicEgypt;
  }
}

/// The one place that turns a number into what a customer reads.
///
/// Configured once at startup (the generated app from its build values, the
/// platform preview from the app it is previewing) and read by every
/// feature's own format helper, so a price, a count and a date's digits
/// agree on every screen.
abstract final class AppMoney {
  static AppCurrency currency = AppCurrency.egp;
  static AppLanguage language = AppLanguage.arabicEgypt;

  /// Applies an app's settings. A null or unknown value keeps the default,
  /// so the call is safe for a build that predates the setting.
  static void apply({String? currencyCode, String? languageCode}) {
    currency = AppCurrency.byCode(currencyCode);
    language = AppLanguage.byCode(languageCode);
  }

  /// Back to the defaults, for a test or a preview that has no app.
  static void reset() {
    currency = AppCurrency.egp;
    language = AppLanguage.arabicEgypt;
  }

  /// Whether numbers print in Arabic-Indic digits (٠١٢) or Latin ones.
  static bool get arabicDigits => language.isArabic;

  static const _arabicDigits = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  /// Western digits -> the app's digits. Anything that is not a digit
  /// (a minus sign, a separator, a letter) is left alone.
  static String digits(String value) {
    if (!arabicDigits) return value;
    return value.split('').map((c) {
      final i = '0123456789'.indexOf(c);
      return i < 0 ? c : _arabicDigits[i];
    }).join();
  }

  /// The one place server text goes before it is drawn.
  ///
  /// The owner's words stay exactly as the server sent them, digits included:
  /// an Arabic app shows what the server wrote, because the server may have
  /// written an order code that has to read the same everywhere. An English
  /// app reads the Arabic-Indic digits as Latin, because a number is a number
  /// and an English screen reads «طلب 1043», not «طلب ١٠٤٣».
  static String serverText(String value) =>
      arabicDigits ? value : normalizeDigits(value);

  /// An identifier the customer reads, types or says out loud: an order
  /// number, a tracking number, a coupon code. Its digits are Latin in both
  /// languages, because «SO-٢٨٤١» cannot be typed into a courier's site.
  static String code(String value) => value.split('').map((c) {
    final i = _arabicDigits.indexOf(c);
    return i < 0 ? c : '$i';
  }).join();

  /// An English count with its noun in agreement: «1 review», «2 reviews».
  ///
  /// The catalogues write one template per count, so the singular is made from
  /// the plural noun. Arabic keeps its own template: the owner asked for the
  /// English form, and Arabic's own counting rules are not this function's
  /// business.
  static String oneCount(String rendered) {
    if (arabicDigits) return rendered;
    final match = RegExp(r'(^|[^\d])1(\s+)([A-Za-z]+)').firstMatch(rendered);
    if (match == null) return rendered;
    final word = match[3]!;
    // A few nouns already end in -ie, so they only lose the s.
    const keepTheE = {'calories': 'calorie', 'cookies': 'cookie'};
    final one =
        keepTheE[word] ??
        (word.endsWith('ies') && word.length > 3
            ? '${word.substring(0, word.length - 3)}y'
            : word.endsWith('s') && !word.endsWith('ss')
            ? word.substring(0, word.length - 1)
            : word);
    if (one == word) return rendered;
    final start =
        match.start + match[1]!.length + 1 + match[2]!.length;
    return rendered.replaceRange(start, start + word.length, one);
  }

  /// Any digits -> the app's digits. The server writes sizes and codes in
  /// Arabic-Indic digits, and an English app still has to read them as 40, 41.
  static String normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final latin = value.split('').map((c) {
      final i = arabic.indexOf(c);
      return i < 0 ? c : '$i';
    }).join();
    return digits(latin);
  }

  /// 1499 -> "١٬٤٩٩": the amount alone, for a styled symbol next to it.
  static String amount(num value) {
    final fixed = value.toStringAsFixed(currency.decimals);
    final dot = fixed.indexOf('.');
    final whole = dot < 0 ? fixed : fixed.substring(0, dot);
    final rest = dot < 0 ? '' : fixed.substring(dot);
    return digits('${_group(whole)}$rest');
  }

  /// 1499 -> "١٬٤٩٩ ج.م" / "$19.99": the amount with its currency.
  static String price(num value) {
    final text = amount(value);
    final symbol = currency.shownSymbol;
    return currency.symbolBefore ? '$symbol$text' : '$text $symbol';
  }

  /// 1240 -> "١٬٢٤٠" (rating counts, sold counts, quantities). A count is
  /// not money, so it never takes the currency's decimals.
  static String count(num value) => digits(_group(value.toStringAsFixed(0)));

  /// Groups a whole number's digits the way the app's script writes them.
  static String _group(String whole) {
    var sign = '';
    var body = whole;
    if (body.startsWith('-')) {
      sign = '-';
      body = body.substring(1);
    }
    final separator = arabicDigits ? '٬' : ',';
    final out = StringBuffer();
    for (var i = 0; i < body.length; i++) {
      if (i > 0 && (body.length - i) % 3 == 0) out.write(separator);
      out.write(body[i]);
    }
    return '$sign$out';
  }
}
