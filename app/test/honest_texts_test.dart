import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Known limits (owner decision relayed 2026-12-02): the exported source carries whole
// connector packages and the preview is the template's own (tpl-*), not the client's
// selection. The UI must not claim otherwise.
void main() {
  String read(String p) => File(p).readAsStringSync();

  test('source page does not claim the selected features only', () {
    final s = read('lib/ui/platform_features.dart');
    expect(s.contains('بنفس المميزات اللي اخترتها'), isFalse);
    expect(
      s.contains(
        'السورس بيضم حزم الميزات كاملة، والشاشات المعروضة حسب اختيارك',
      ),
      isTrue,
    );
    expect(s.contains('١٬٢٤٠'), isFalse);
    expect(s.contains('٤٫٨ م.ب'), isFalse);
  });

  test('welcome page does not say the preview follows each choice', () {
    final s = read('lib/ui/welcome_page.dart');
    expect(s.contains('ويتحدث مع كل اختيار'), isFalse);
    expect(s.contains('ببيانات تجريبية'), isTrue);
  });

  test('the preview takes the selected features (limit lifted by #55)', () {
    final s = read('lib/shell/embed_route.dart');
    expect(
      s.contains(
        'static String urlFor(String templateId, {List<String>? features})',
      ),
      isTrue,
    );
  });
}
