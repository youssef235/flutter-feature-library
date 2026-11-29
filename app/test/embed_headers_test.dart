import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The embedded preview is an iframe of the same origin. Pages serves this
/// file as response headers, so only our own pages may frame the site.
void main() {
  test('the site can be framed by its own origin only', () {
    final text = File('web/_headers').readAsStringSync();
    expect(text, contains("frame-ancestors 'self'"));
    expect(text, contains('X-Frame-Options: SAMEORIGIN'));
    expect(text, isNot(contains('frame-ancestors *')));
    expect(text, isNot(contains('ALLOWALL')));
  });
}
