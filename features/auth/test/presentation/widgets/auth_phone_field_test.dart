/// The phone field is a phone field: a country key, digits only, and a length
/// cap the user feels while typing. It used to take 23 digits and any
/// character, with the check only at submit (Ahmed, 14 Dec 2026).
library;

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(AuthIdentifierField field) => MaterialApp(
  home: Scaffold(body: Form(child: field)),
);

void main() {
  test('a phone number is validated as a key plus 8-15 digits', () {
    String? v(String s) =>
        AuthIdentifierField.validate(IdentifierMode.phone, s);
    expect(v('+201012345678'), isNull);
    expect(v('+966501234567'), isNull);
    expect(v('01012345678'), isNotNull, reason: 'no country key');
    expect(v('+201012345678901234'), isNotNull, reason: 'too long');
    expect(v('+20123'), isNotNull, reason: 'too short');
    expect(v('+20abc'), isNotNull);
  });

  test('Arabic-Indic digits become ASCII and letters are dropped', () {
    const f = PhoneDigitsFormatter();
    final out = f.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '+٢٠١٠١٢abc٣٤'),
    );
    expect(out.text, '+20101234');
  });

  testWidgets('the field opens on +20 and caps at E.164 length', (
    tester,
  ) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _host(AuthIdentifierField(mode: IdentifierMode.phone, controller: c)),
    );
    expect(c.text, '+20');

    // 23 digits typed after the key: the field keeps 15 digits in total.
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      '+20${List.filled(23, '1').join()}',
    );
    expect(c.text, '+201111111111111');
    expect(c.text.length, 16);
    expect(
      AuthIdentifierField.validate(IdentifierMode.phone, c.text),
      isNull,
      reason: 'what the field holds is always a valid number',
    );
  });

  testWidgets('picking a country key rewrites the prefix, keeps the digits', (
    tester,
  ) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      _host(AuthIdentifierField(mode: IdentifierMode.phone, controller: c)),
    );
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      '+201012345678',
    );
    await tester.tap(find.byKey(const Key('auth.dialCode')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+966').last);
    await tester.pumpAndSettle();
    expect(c.text, '+9661012345678');
  });
}
