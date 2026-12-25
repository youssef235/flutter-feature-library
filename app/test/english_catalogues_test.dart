/// A guard for the English side of the language campaign: an `en` catalogue
/// must not carry Arabic.
///
/// The static screen guard keeps Arabic out of the widgets; this one keeps it
/// out of the words the widgets draw. It caught `itemsJoin: '، '` — the Arabic
/// comma — in an English order summary.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _arabic = RegExp(r'[\u0600-\u06FF]');

/// The `en` instance of a catalogue, as source text.
String? _englishBlock(String src) {
  final start =
      RegExp(r'static const \w+ en = \w+\(').firstMatch(src) ??
      RegExp(r'\ben: \w+\(').firstMatch(src);
  if (start == null) return null;
  var depth = 1;
  var i = start.end;
  while (i < src.length && depth > 0) {
    final char = src[i];
    if (char == '(') depth++;
    if (char == ')') depth--;
    i++;
  }
  return src.substring(start.end, i);
}

void main() {
  test('no English catalogue carries Arabic', () {
    final root = Directory('../features');
    expect(root.existsSync(), isTrue, reason: 'run from app/');

    final offenders = <String>[];
    var checked = 0;
    for (final file in root.listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll('\\', '/');
      if (!path.endsWith('_strings.dart')) continue;
      final block = _englishBlock(file.readAsStringSync());
      if (block == null) continue;
      checked++;
      final rel = path.substring(path.indexOf('features/'));
      final lines = block.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        if (_arabic.hasMatch(line)) {
          offenders.add('$rel: ${line.trim()}');
        }
      }
    }

    expect(checked, greaterThan(20), reason: 'the walk found the catalogues');
    expect(
      offenders,
      isEmpty,
      reason:
          'An English catalogue must read English. An Arabic mark (a comma, a '
          'question mark, a digit) still shows in an English app:\n'
          '${offenders.join('\n')}',
    );
  });
}
