/// The bundled fonts must draw the characters a merchant types, not empty boxes.
///
/// The web build ships subsets of the four families (tools/subset_fonts.py), cut
/// by Unicode block rather than by the characters our own screens happen to use:
/// a product name, a customer name or a category is the owner's text, and it can
/// contain letters no screen in this repo shows. A subset that misses one of
/// them turns it into tofu — a defect the customer sees, not a size win.
///
/// So this renders characters through the real families and compares the pixels
/// with the pixels of a character no bundled font has. With only the app's own
/// families loaded, a character none of them carries paints no ink at all
/// (measured: `\u4E00` gives an empty picture in every family). A character
/// that paints nothing is the defect: on a phone it is a blank, and on the web
/// it is whatever the browser's own fallback happens to supply.
library;

import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goldens/golden_support.dart';

/// A character no bundled family carries, so it always draws the .notdef box.
const _tofuChar = '\u4E00';

/// The families the generated app can be built with (MidnightThemeConfig picks
/// two of them per app; the web build loads all four).
const _families = <String>[
  'Alexandria',
  'IBMPlexSansArabic',
  'Cairo',
  'NotoSansArabic',
];

/// Letters outside the everyday Arabic a screen uses: Farsi/Urdu/Pashto letters
/// that merchants do type into product names.
const _rareArabic = 'ژگچپڤ';

/// Arabic-Indic and Extended Arabic-Indic digits, and Latin digits.
const _arabicIndic = '٠١٢٣٤٥٦٧٨٩';
const _extendedArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
const _latinDigits = '0123456789';

/// A name as an owner might type it: rare letters, Arabic-Indic digits, a
/// tashkeel mark and a Latin brand.
const _merchantName = 'شاحن ژگچپ ڤ ٢٠٢٦ — Casio Ğ';

/// Renders [text] in [family] and returns the set of painted pixels.
///
/// [fallback] mirrors the app: by default the style carries the same fallback
/// chain [MidnightType] gives every screen, because that is what draws the
/// customer's text. Set it false to measure one font file on its own.
///
/// Two renders are the same drawing when their painted pixels are the same set:
/// the ink pattern, not the image size, is what tells a glyph from a box.
Future<Set<int>> _ink(
  String text,
  String family, {
  double size = 40,
  bool fallback = true,
}) async {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback ? MidnightType.fallbackFor(family) : null,
        fontSize: size,
        color: const Color(0xFF000000),
      ),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
  final width = painter.width.ceil() + 4;
  final height = painter.height.ceil() + 4;
  final recorder = ui.PictureRecorder();
  painter.paint(ui.Canvas(recorder), const Offset(2, 2));
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final bytes = data!.buffer.asUint8List();
  final ink = <int>{};
  for (var i = 0; i < bytes.length; i += 4) {
    if (bytes[i + 3] > 0x20) ink.add(i ~/ 4);
  }
  return ink;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadGoldenFonts);

  test('a character no font has paints nothing, so the check can fail', () async {
    // The control. "Missing" in this environment means no ink at all, so every
    // check below reduces to "this character painted something". That only
    // means anything if a character that is present does paint, which the same
    // loop proves.
    for (final family in _families) {
      expect(
        await _ink(_tofuChar, family),
        isEmpty,
        reason: '$family invented ink for a character it does not have',
      );
      expect(
        await _ink('ا', family),
        isNotEmpty,
        reason: '$family drew nothing for a letter it does have',
      );
    }
  });

  test('every family draws the rare Arabic letters, not tofu', () async {
    for (final family in _families) {
      for (final char in _rareArabic.split('')) {
        expect(
          await _ink(char, family),
          isNotEmpty,
          reason: '$family draws "$char" as nothing at all',
        );
      }
    }
  });

  test('every family draws Arabic-Indic, extended and Latin digits', () async {
    for (final family in _families) {
      for (final digits in [_arabicIndic, _extendedArabicIndic, _latinDigits]) {
        for (final char in digits.split('')) {
          expect(
            await _ink(char, family),
            isNotEmpty,
            reason: '$family draws "$char" as nothing at all',
          );
        }
      }
    }
  });

  test('a merchant name full of rare characters draws as text, not boxes', () async {
    for (final family in _families) {
      final drawn = await _ink(_merchantName, family);
      // The same number of characters, all of them tofu: if the name rendered
      // as boxes, this is the picture it would be.
      final allBoxes = await _ink(
        List.filled(_merchantName.replaceAll(' ', '').length, _tofuChar).join(),
        family,
      );
      expect(drawn, isNot(equals(allBoxes)), reason: '$family drew boxes');
      expect(drawn, isNotEmpty);
      // Every character of the name, on its own: one blank in the middle of a
      // name is still a name the customer reads wrong.
      for (final char in _merchantName.split('')) {
        if (char == ' ') continue;
        expect(
          await _ink(char, family),
          isNotEmpty,
          reason: '$family leaves "$char" of "$_merchantName" blank',
        );
      }
    }
  });

  test('the app text style draws the merchant name, not boxes', () async {
    final style = MidnightType.body;
    final family = style.fontFamily!;
    final painter = TextPainter(
      text: TextSpan(text: _merchantName, style: style),
      textDirection: TextDirection.rtl,
    )..layout();
    expect(painter.width, greaterThan(0));
    final drawn = await _ink(_merchantName, family, size: style.fontSize!);
    expect(drawn, isNotEmpty, reason: '$family drew the name as nothing');
  });

  test('coverage the fonts themselves carry: what a subset cannot add', () async {
    // Recorded, not wished for: these families have no glyphs for the Arabic
    // presentation forms or Latin Extended-A, so a subset cannot keep them.
    // This test pins the current facts; when a family gains them, it fails and
    // the note above gets updated.
    final noto = await _ink('\uFE8E', 'NotoSansArabic', fallback: false);
    final notoTofu = await _ink(_tofuChar, 'NotoSansArabic', fallback: false);
    expect(noto, isNot(equals(notoTofu)), reason: 'Noto keeps presentation forms');

    final cairo = await _ink('ş', 'Cairo', fallback: false);
    final cairoTofu = await _ink(_tofuChar, 'Cairo', fallback: false);
    expect(cairo, isNot(equals(cairoTofu)), reason: 'Cairo carries Latin Extended-A');

    final plex = await _ink('ş', 'IBMPlexSansArabic', fallback: false);
    final plexTofu = await _ink(_tofuChar, 'IBMPlexSansArabic', fallback: false);
    expect(
      plex,
      equals(plexTofu),
      reason: 'IBM Plex Sans Arabic has no Latin Extended-A glyph of its own: '
          'this is the gap the declared fallback family covers, and a bigger '
          'subset cannot, because the glyph was never in the file',
    );
  });
}
