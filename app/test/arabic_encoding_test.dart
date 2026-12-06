import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Arabic literals are written as UTF-8 bytes', () {
    const word = 'بَنّاء';
    // ب َ ن ّ ا ء - six code points, two UTF-8 bytes each.
    expect(utf8.encode(word).length, 12);
    expect(word.length, 6);
  });
}
