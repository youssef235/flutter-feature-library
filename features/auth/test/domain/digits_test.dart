import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// A customer types what their keyboard gives: Arabic-Indic, Persian or ASCII
/// digits. The server keeps one string, so all three arrive as ASCII.
void main() {
  test('Arabic-Indic digits become ASCII', () {
    expect(normalizeDigits('٣٩٠٢٨٢'), '390282');
  });

  test('Persian digits become ASCII', () {
    expect(normalizeDigits('۱۲۳۴۵۶'), '123456');
  });

  test('ASCII, letters and punctuation are left alone', () {
    expect(normalizeDigits('390282'), '390282');
    expect(normalizeDigits('user@banna.app'), 'user@banna.app');
    expect(normalizeDigits('+٢٠١١٢٢١١٨٧٧٩'), '+201122118779');
  });
}
