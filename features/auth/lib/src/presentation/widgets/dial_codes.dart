/// The country keys a phone field offers, as data instead of a widget list.
///
/// Egypt is first because the platform's own market is Egypt, and it is the
/// key the field opens on. The list covers the Arab world and the countries
/// most of its residents call, live in or travel to; the flag is drawn from
/// the ISO code, so nothing here repeats an emoji by hand.
library;

/// One country key: what it is called in Arabic, its dial code and its ISO
/// code (the source of the flag).
class DialCode {
  const DialCode(this.code, this.name, this.iso);

  /// The dial code as it is dialled, with the plus: `+20`.
  final String code;

  /// The country's name in Arabic, the way it is said, not translated.
  final String name;

  /// ISO 3166-1 alpha-2, used for the flag.
  final String iso;

  /// The flag as a pair of regional-indicator symbols: no asset, no package.
  String get flag {
    if (iso.length != 2) return '';
    const base = 0x1F1E6;
    final upper = iso.toUpperCase();
    return String.fromCharCodes([
      base + upper.codeUnitAt(0) - 0x41,
      base + upper.codeUnitAt(1) - 0x41,
    ]);
  }

  /// The digits of the key, without the plus.
  int get length => code.replaceAll('+', '').length;
}

/// The key a phone field starts on.
const String defaultDialCode = '+20';

/// Every country the field offers, Egypt first.
const List<DialCode> dialCodes = <DialCode>[
  DialCode('+20', 'مصر', 'EG'),
  DialCode('+966', 'السعودية', 'SA'),
  DialCode('+971', 'الإمارات', 'AE'),
  DialCode('+965', 'الكويت', 'KW'),
  DialCode('+974', 'قطر', 'QA'),
  DialCode('+973', 'البحرين', 'BH'),
  DialCode('+968', 'عُمان', 'OM'),
  DialCode('+962', 'الأردن', 'JO'),
  DialCode('+961', 'لبنان', 'LB'),
  DialCode('+964', 'العراق', 'IQ'),
  DialCode('+970', 'فلسطين', 'PS'),
  DialCode('+963', 'سوريا', 'SY'),
  DialCode('+967', 'اليمن', 'YE'),
  DialCode('+218', 'ليبيا', 'LY'),
  DialCode('+216', 'تونس', 'TN'),
  DialCode('+213', 'الجزائر', 'DZ'),
  DialCode('+212', 'المغرب', 'MA'),
  DialCode('+222', 'موريتانيا', 'MR'),
  DialCode('+249', 'السودان', 'SD'),
  DialCode('+252', 'الصومال', 'SO'),
  DialCode('+253', 'جيبوتي', 'DJ'),
  DialCode('+269', 'جزر القمر', 'KM'),
  DialCode('+90', 'تركيا', 'TR'),
  DialCode('+98', 'إيران', 'IR'),
  DialCode('+92', 'باكستان', 'PK'),
  DialCode('+91', 'الهند', 'IN'),
  DialCode('+880', 'بنغلاديش', 'BD'),
  DialCode('+94', 'سريلانكا', 'LK'),
  DialCode('+977', 'نيبال', 'NP'),
  DialCode('+63', 'الفلبين', 'PH'),
  DialCode('+62', 'إندونيسيا', 'ID'),
  DialCode('+60', 'ماليزيا', 'MY'),
  DialCode('+65', 'سنغافورة', 'SG'),
  DialCode('+66', 'تايلاند', 'TH'),
  DialCode('+84', 'فيتنام', 'VN'),
  DialCode('+86', 'الصين', 'CN'),
  DialCode('+81', 'اليابان', 'JP'),
  DialCode('+82', 'كوريا الجنوبية', 'KR'),
  DialCode('+234', 'نيجيريا', 'NG'),
  DialCode('+254', 'كينيا', 'KE'),
  DialCode('+251', 'إثيوبيا', 'ET'),
  DialCode('+255', 'تنزانيا', 'TZ'),
  DialCode('+256', 'أوغندا', 'UG'),
  DialCode('+27', 'جنوب أفريقيا', 'ZA'),
  DialCode('+233', 'غانا', 'GH'),
  DialCode('+1', 'أمريكا', 'US'),
  DialCode('+1', 'كندا', 'CA'),
  DialCode('+44', 'بريطانيا', 'GB'),
  DialCode('+353', 'أيرلندا', 'IE'),
  DialCode('+33', 'فرنسا', 'FR'),
  DialCode('+49', 'ألمانيا', 'DE'),
  DialCode('+39', 'إيطاليا', 'IT'),
  DialCode('+34', 'إسبانيا', 'ES'),
  DialCode('+351', 'البرتغال', 'PT'),
  DialCode('+31', 'هولندا', 'NL'),
  DialCode('+32', 'بلجيكا', 'BE'),
  DialCode('+41', 'سويسرا', 'CH'),
  DialCode('+43', 'النمسا', 'AT'),
  DialCode('+46', 'السويد', 'SE'),
  DialCode('+47', 'النرويج', 'NO'),
  DialCode('+45', 'الدنمارك', 'DK'),
  DialCode('+358', 'فنلندا', 'FI'),
  DialCode('+48', 'بولندا', 'PL'),
  DialCode('+40', 'رومانيا', 'RO'),
  DialCode('+30', 'اليونان', 'GR'),
  DialCode('+7', 'روسيا', 'RU'),
  DialCode('+380', 'أوكرانيا', 'UA'),
  DialCode('+61', 'أستراليا', 'AU'),
  DialCode('+64', 'نيوزيلندا', 'NZ'),
  DialCode('+55', 'البرازيل', 'BR'),
  DialCode('+54', 'الأرجنتين', 'AR'),
  DialCode('+52', 'المكسيك', 'MX'),
];

/// The key [text] opens with, longest first so `+212` never reads `+2`.
String? dialCodeOf(String text) {
  final t = text.replaceAll(RegExp(r'[^0-9+]'), '');
  final sorted = [...dialCodes]..sort((a, b) => b.code.length.compareTo(a.code.length));
  for (final d in sorted) {
    if (t.startsWith(d.code)) return d.code;
  }
  return null;
}

/// The country behind [code], Egypt when nothing matches.
DialCode dialCodeEntry(String code) {
  for (final d in dialCodes) {
    if (d.code == code) return d;
  }
  return dialCodes.first;
}
