/// The bottom bar is platform chrome: it follows the app's language, never the
/// device's. An English app showed «الرئيسية · مواعيدي · حسابي · المزيد» on every
/// screen; these tests pin the English words that replace them.
library;

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/shell/preview_shell.dart';

final _arabic = RegExp(r'[\u0600-\u06FF]');

void main() {
  tearDown(AppMoney.reset);

  test('every preset tab carries an English word', () {
    expect(Presets.tabs, isNotEmpty);
    for (final entry in Presets.tabs.entries) {
      for (final tab in entry.value) {
        expect(tab.labelEn, isNotNull,
            reason: '${entry.key} tab «${tab.label}» has no English word');
        expect(_arabic.hasMatch(tab.labelEn!), isFalse,
            reason: '${entry.key} tab «${tab.label}» English still reads Arabic');
      }
    }
  });

  test('every family tab carries an English word', () {
    for (final tab in familyTabs) {
      expect(tab.labelEn, isNotNull, reason: '«${tab.label}» has no English');
      expect(_arabic.hasMatch(tab.labelEn!), isFalse,
          reason: '«${tab.label}» English still reads Arabic');
    }
  });

  test('the label follows the language, not the device', () {
    final tab = PreviewTab('حسابي', Icons.person_outline, '/profile',
        labelEn: 'Account');
    expect(tab.labelFor(true), 'حسابي');
    expect(tab.labelFor(false), 'Account');
    // A tab the platform has no English for keeps its own word rather than
    // inventing one.
    final plain = PreviewTab('عروض', Icons.local_offer_outlined, '/offers');
    expect(plain.labelFor(false), 'عروض');
  });
}
