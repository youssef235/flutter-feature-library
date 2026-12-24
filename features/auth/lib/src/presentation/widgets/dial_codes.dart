/// The country keys a phone field offers, as data instead of a widget list.
///
/// Egypt is first because the platform's own market is Egypt, and it is the
/// key the field opens on. The list covers the Arab world and the countries
/// most of its residents call, live in or travel to; the flag is drawn from
/// the ISO code, so nothing here repeats an emoji by hand.
library;

import 'package:app_core/app_core.dart';

/// One country key: what it is called in Arabic, its dial code and its ISO
/// code (the source of the flag).
class DialCode {
  const DialCode(this.code, this.name, this.iso, this.english);

  /// The dial code as it is dialled, with the plus: `+20`.
  final String code;

  /// The country's name in Arabic, the way it is said, not translated.
  final String name;

  /// The same country in English, for an app that speaks English.
  final String english;

  /// The name in the app's own language.
  String get label => AppMoney.language.isArabic ? name : english;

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
  DialCode('+20', 'مصر', 'EG', 'Egypt'),
  DialCode('+966', 'السعودية', 'SA', 'Saudi Arabia'),
  DialCode('+971', 'الإمارات', 'AE', 'United Arab Emirates'),
  DialCode('+965', 'الكويت', 'KW', 'Kuwait'),
  DialCode('+974', 'قطر', 'QA', 'Qatar'),
  DialCode('+973', 'البحرين', 'BH', 'Bahrain'),
  DialCode('+968', 'عُمان', 'OM', 'Oman'),
  DialCode('+962', 'الأردن', 'JO', 'Jordan'),
  DialCode('+961', 'لبنان', 'LB', 'Lebanon'),
  DialCode('+964', 'العراق', 'IQ', 'Iraq'),
  DialCode('+970', 'فلسطين', 'PS', 'Palestine'),
  DialCode('+963', 'سوريا', 'SY', 'Syria'),
  DialCode('+967', 'اليمن', 'YE', 'Yemen'),
  DialCode('+218', 'ليبيا', 'LY', 'Libya'),
  DialCode('+216', 'تونس', 'TN', 'Tunisia'),
  DialCode('+213', 'الجزائر', 'DZ', 'Algeria'),
  DialCode('+212', 'المغرب', 'MA', 'Morocco'),
  DialCode('+222', 'موريتانيا', 'MR', 'Mauritania'),
  DialCode('+249', 'السودان', 'SD', 'Sudan'),
  DialCode('+252', 'الصومال', 'SO', 'Somalia'),
  DialCode('+253', 'جيبوتي', 'DJ', 'Djibouti'),
  DialCode('+269', 'جزر القمر', 'KM', 'Comoros'),
  DialCode('+90', 'تركيا', 'TR', 'Türkiye'),
  DialCode('+98', 'إيران', 'IR', 'Iran'),
  DialCode('+92', 'باكستان', 'PK', 'Pakistan'),
  DialCode('+91', 'الهند', 'IN', 'India'),
  DialCode('+880', 'بنغلاديش', 'BD', 'Bangladesh'),
  DialCode('+94', 'سريلانكا', 'LK', 'Sri Lanka'),
  DialCode('+977', 'نيبال', 'NP', 'Nepal'),
  DialCode('+63', 'الفلبين', 'PH', 'The Philippines'),
  DialCode('+62', 'إندونيسيا', 'ID', 'Indonesia'),
  DialCode('+60', 'ماليزيا', 'MY', 'Malaysia'),
  DialCode('+65', 'سنغافورة', 'SG', 'Singapore'),
  DialCode('+66', 'تايلاند', 'TH', 'Thailand'),
  DialCode('+84', 'فيتنام', 'VN', 'Vietnam'),
  DialCode('+86', 'الصين', 'CN', 'China'),
  DialCode('+81', 'اليابان', 'JP', 'Japan'),
  DialCode('+82', 'كوريا الجنوبية', 'KR', 'South Korea'),
  DialCode('+234', 'نيجيريا', 'NG', 'Nigeria'),
  DialCode('+254', 'كينيا', 'KE', 'Kenya'),
  DialCode('+251', 'إثيوبيا', 'ET', 'Ethiopia'),
  DialCode('+255', 'تنزانيا', 'TZ', 'Tanzania'),
  DialCode('+256', 'أوغندا', 'UG', 'Uganda'),
  DialCode('+27', 'جنوب أفريقيا', 'ZA', 'South Africa'),
  DialCode('+233', 'غانا', 'GH', 'Ghana'),
  DialCode('+1', 'أمريكا', 'US', 'United States'),
  DialCode('+1', 'كندا', 'CA', 'Canada'),
  DialCode('+44', 'بريطانيا', 'GB', 'United Kingdom'),
  DialCode('+353', 'أيرلندا', 'IE', 'Ireland'),
  DialCode('+33', 'فرنسا', 'FR', 'France'),
  DialCode('+49', 'ألمانيا', 'DE', 'Germany'),
  DialCode('+39', 'إيطاليا', 'IT', 'Italy'),
  DialCode('+34', 'إسبانيا', 'ES', 'Spain'),
  DialCode('+351', 'البرتغال', 'PT', 'Portugal'),
  DialCode('+31', 'هولندا', 'NL', 'Netherlands'),
  DialCode('+32', 'بلجيكا', 'BE', 'Belgium'),
  DialCode('+41', 'سويسرا', 'CH', 'Switzerland'),
  DialCode('+43', 'النمسا', 'AT', 'Austria'),
  DialCode('+46', 'السويد', 'SE', 'Sweden'),
  DialCode('+47', 'النرويج', 'NO', 'Norway'),
  DialCode('+45', 'الدنمارك', 'DK', 'Denmark'),
  DialCode('+358', 'فنلندا', 'FI', 'Finland'),
  DialCode('+48', 'بولندا', 'PL', 'Poland'),
  DialCode('+40', 'رومانيا', 'RO', 'Romania'),
  DialCode('+30', 'اليونان', 'GR', 'Greece'),
  DialCode('+7', 'روسيا', 'RU', 'Russia'),
  DialCode('+380', 'أوكرانيا', 'UA', 'Ukraine'),
  DialCode('+61', 'أستراليا', 'AU', 'Australia'),
  DialCode('+64', 'نيوزيلندا', 'NZ', 'New Zealand'),
  DialCode('+55', 'البرازيل', 'BR', 'Brazil'),
  DialCode('+54', 'الأرجنتين', 'AR', 'Argentina'),
  DialCode('+52', 'المكسيك', 'MX', 'Mexico'),
];

/// The key [text] opens with, longest first so `+212` never reads `+2`.
String? dialCodeOf(String text) {
  final t = text.replaceAll(RegExp(r'[^0-9+]'), '');
  final sorted = [...dialCodes]
    ..sort((a, b) => b.code.length.compareTo(a.code.length));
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
