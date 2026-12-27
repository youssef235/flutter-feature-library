/// A guard for the Modern Standard Arabic campaign.
///
/// The owner asked for فصحى in the platform and in the apps it builds:
/// «دلوقتي» is «الآن», «مش» is «ليس», «عشان» is «لأجل». Every catalogue word
/// and every dashboard label must read that way. The guard reads the same
/// words a screen draws and fails on a colloquial one, so the dialect cannot
/// creep back in with the next screen.
///
/// [colloquialBaseline] holds what is still colloquial: the campaign shrinks
/// it file by file, and the guard fails if anything new appears. A string that
/// leaves the baseline and comes back is caught too.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Words and shapes that are Egyptian colloquial, never فصحى.
const colloquialWords = [
  'دلوقتي', 'دلوقت', 'عايز', 'عاوز', 'عايزة', 'عاوزة', 'عايزين', //
  'مش', 'لسه', 'لسا', 'كمان', 'عشان', 'علشان', 'حاجة', 'حاجات',
  'بتاع', 'بتاعة', 'اللي', 'ايه', 'إيه', 'فين', 'ليه', 'خلاص',
  'برضه', 'كده', 'دي', 'ده', 'دا', 'دول', 'منين', 'ازاي', 'إزاي',
  'امتى', 'يا فندم', 'مفيش', 'تاني', 'تانيين', 'أوي',
  'شوية', 'كويس', 'بص', 'شوف', 'هات', 'طيب', 'أيوه', 'ايوه',
  'لأ', 'عندك', 'معاك', 'محتاج', 'تقدر', 'ينفع', 'مينفعش', 'مبقاش',
  'متنساش', 'بعدين', 'خليك', 'مضفتش', 'اتشال', 'اتلغى', 'اتسلم',
  'اتأكد', 'اتعمل', 'اتجهز',
  // The same verbs in the past with the ت ending: «اتسلمت» is «تم التسليم».
  // The bare forms above miss them, and one shipped as an orders tab label.
  'اتسلمت', 'اتلغت', 'اتأكدت', 'اتعملت', 'اتجهزت', 'اتشالت', 'مبيشتغلش',
];

/// The server's own spelling of a platform sentence, kept only so an English
/// app can still translate what an older server sent. A key here is data, not
/// words the app draws, so the guard leaves it alone.
const _serverSpellings = {'اتسلمت'};

/// A verb in the colloquial future: هيوصل، هتلاقي، هنجهز. فصحى writes
/// «سيصل» or «سوف يصل» instead.
final _colloquialFuture = RegExp(
  r'(?<![\u0600-\u06FF])ه[\u0628-\u064A][\u0628-\u064A]{2,}',
);

/// Words that begin with ه and are فصحى, so the future shape skips them.
const _fineWithHa = {
  'هذه', 'هذا', 'هو', 'هي', 'هناك', 'هل', 'هنا', 'هم', 'هما', 'هؤلاء', //
  'هدف', 'هيكل', 'هاتف', 'هوية',
};

final _literal = RegExp(r"'([^'\n]*[\u0600-\u06FF][^'\n]*)'");

/// The colloquial marks in [text], empty when it reads فصحى.
List<String> colloquialMarks(String text) {
  final marks = <String>{};
  for (final word in colloquialWords) {
    final pattern = RegExp(
      '(?<![\u0600-\u06FF])${RegExp.escape(word)}(?![\u0600-\u06FF])',
    );
    if (pattern.hasMatch(text)) marks.add(word);
  }
  for (final match in _colloquialFuture.allMatches(text)) {
    final word = match[0]!;
    if (!_fineWithHa.contains(word)) marks.add(word);
  }
  return marks.toList()..sort();
}

/// Every Arabic word a screen can draw, as "file\u0000text".
Map<String, List<String>> _colloquialNow() {
  final found = <String, List<String>>{};
  void record(String file, String text) {
    if (file.endsWith('format/platform_text.dart') &&
        _serverSpellings.contains(text.trim())) {
      return;
    }
    final marks = colloquialMarks(text);
    if (marks.isEmpty) return;
    // One path shape in the baseline, whatever the runner's working dir is.
    found['${file.replaceFirst('../', '')}\u0000$text'] = marks;
  }

  final files =
      [
        ...Directory('../features').listSync(recursive: true).whereType<File>(),
        ...Directory('../core/lib/src')
            .listSync(recursive: true)
            .whereType<File>(),
      ].where(
        (f) =>
            (f.path.endsWith('_strings.dart') ||
                f.path.endsWith('_messages.dart')) &&
            f.path.contains('/lib/') &&
            !f.path.contains('/test/'),
      );
  for (final file in files) {
    final source = file.readAsStringSync();
    for (final match in _literal.allMatches(source)) {
      record(file.path, match[1]!);
    }
  }

  // The dashboard's own screens live in the app package; they are the
  // platform's words too, so they carry the same guard.
  for (final file in Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))) {
    final source = file.readAsStringSync();
    for (final match in _literal.allMatches(source)) {
      record(file.path, match[1]!);
    }
  }

  final assets = Directory('assets/features');
  if (assets.existsSync()) {
    for (final file in assets.listSync().whereType<File>()) {
      if (!file.path.endsWith('.json')) continue;
      final data = jsonDecode(file.readAsStringSync());
      void walk(Object? node) {
        if (node is Map) {
          for (final entry in node.entries) {
            if (entry.key == 'ar' && entry.value is String) {
              record(file.path, entry.value as String);
            } else {
              walk(entry.value);
            }
          }
        } else if (node is List) {
          node.forEach(walk);
        }
      }

      walk(data);
    }
  }
  return found;
}

Map<String, List<String>> _baseline() {
  final raw = File('test/colloquial_baseline.json').readAsStringSync();
  final list = jsonDecode(raw) as List;
  return {
    for (final entry in list)
      '${(entry as Map)['file']}\u0000${entry['text']}': [
        for (final m in entry['markers'] as List) '$m',
      ],
  };
}

void main() {
  // `WRITE_COLLOQUIAL_BASELINE=1 flutter test test/colloquial_guard_test.dart`
  // rewrites the baseline from what the catalogues hold right now. Run it only
  // to record a batch that was just converted, never to silence a regression.
  test('the baseline is the record of what is still colloquial', () {
    if (Platform.environment['WRITE_COLLOQUIAL_BASELINE'] != '1') return;
    final now = _colloquialNow();
    final rows = [
      for (final entry in now.entries)
        {
          'file': entry.key.split('\u0000').first,
          'text': entry.key.split('\u0000').last,
          'markers': entry.value,
        },
    ];
    File('test/colloquial_baseline.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(rows));
  });

  test('no new Egyptian colloquial word reaches a catalogue', () {
    final now = _colloquialNow();
    final baseline = _baseline();
    final added = now.keys.where((k) => !baseline.containsKey(k)).toList();
    expect(
      added,
      isEmpty,
      reason:
          'These strings read Egyptian colloquial. فصحى rewrite needed:\n'
          '${added.map((k) => k.replaceAll('\u0000', '  |  ')).join('\n')}',
    );
  });

  test('the campaign only shrinks the baseline', () {
    final now = _colloquialNow();
    final baseline = _baseline();
    expect(
      now.length,
      lessThanOrEqualTo(baseline.length),
      reason: 'the colloquial count grew: ${now.length} of ${baseline.length}',
    );
  });

  test('the detector knows the words the owner named', () {
    expect(colloquialMarks('دلوقتي'), ['دلوقتي']);
    expect(colloquialMarks('عايز أطلب'), ['عايز']);
    expect(colloquialMarks('مش موجود'), ['مش']);
    expect(colloquialMarks('هيوصل خلال دقايق'), ['هيوصل']);
    expect(colloquialMarks('لا توجد عروض الآن'), isEmpty);
    expect(colloquialMarks('سيصل الطلب خلال دقائق'), isEmpty);
  });
}
