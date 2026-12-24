import 'package:app_core/app_core.dart';
import 'package:feature_auth/src/presentation/widgets/dial_codes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a country reads in the app language', () {
    // The picker used to print Arabic country names whatever the app spoke.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(dialCodes.first.label, 'Egypt');
    expect(
      dialCodes.firstWhere((d) => d.iso == 'SA').label,
      'Saudi Arabia',
    );
    // Every country has an English name, so an English app never falls back to
    // an Arabic one.
    for (final d in dialCodes) {
      expect(d.english.trim(), isNotEmpty, reason: d.iso);
    }

    AppMoney.apply(languageCode: 'ar');
    expect(dialCodes.first.label, 'مصر');
    expect(dialCodes.firstWhere((d) => d.iso == 'SA').label, 'السعودية');
  });

  test('the list still opens on Egypt', () {
    expect(defaultDialCode, '+20');
    expect(dialCodes.first.code, '+20');
    expect(dialCodes.length, 72);
  });
}
