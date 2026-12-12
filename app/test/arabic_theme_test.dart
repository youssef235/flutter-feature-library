import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/ui/arabic_text.dart';
import 'package:banna_app/ui/pui.dart';

void main() {
  // The class, not the instance: every style the theme can hand a widget must
  // name an Arabic family. A style left with a null family is the bug that made
  // a SnackBar read as boxes while the page behind it read fine.
  test('every text style in the platform theme names an Arabic family', () {
    final theme = Pui.theme();
    final styles = arabicTextStyles(theme);
    final bad = <String>[];
    styles.forEach((name, style) {
      if (style == null) return;
      final family = style.fontFamily ?? theme.textTheme.bodyMedium?.fontFamily;
      if (family != Pui.font) bad.add('$name -> $family');
      if ((style.fontFamilyFallback ?? const []).isEmpty) {
        bad.add('$name -> no fallback');
      }
    });
    expect(bad, isEmpty, reason: 'styles without the Arabic family: $bad');
  });

  test('the theme has no text style left with a null family', () {
    final theme = Pui.theme();
    for (final entry in arabicTextStyles(theme).entries) {
      final style = entry.value;
      if (style == null) continue;
      expect(style.fontFamily, isNotNull, reason: entry.key);
    }
  });

  test('the guard has teeth: a theme without withArabicText fails the walk', () {
    // The SnackBar style the app shipped before this fix: no family of its own.
    final raw = ThemeData(
      useMaterial3: true,
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(fontSize: 13),
      ),
    );
    final style = raw.snackBarTheme.contentTextStyle!;
    expect(style.fontFamily, isNull);
    final fixed = withArabicText(raw).snackBarTheme.contentTextStyle!;
    expect(fixed.fontFamily, Pui.font);
  });

  testWidgets('a SnackBar draws with the Arabic family', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: Pui.theme(),
      home: const Scaffold(body: SizedBox()),
    ));
    final context = tester.element(find.byType(Scaffold));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('البناء مش متاح دلوقتي')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final para = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byType(RichText),
      ),
    );
    // ignore: avoid_print
    print('SNACKBAR fontFamily=${para.text.style?.fontFamily}');
    expect(para.text.style?.fontFamily, Pui.font);
  });
}
