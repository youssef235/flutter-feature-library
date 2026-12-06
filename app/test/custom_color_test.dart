import 'package:banna_app/pages/wizard/custom_color_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizeHex takes both forms and rejects the rest', () {
    expect(normalizeHex('0ea5e9'), '0EA5E9');
    expect(normalizeHex('#0EA5E9'), '0EA5E9');
    expect(normalizeHex('  7c5cff '), '7C5CFF');
    expect(normalizeHex('0EA5E'), isNull);
    expect(normalizeHex('zzzzzz'), isNull);
    expect(normalizeHex(''), isNull);
  });

  test('contrastRatio matches the WCAG pair for black on white', () {
    expect(contrastRatio(Colors.black, Colors.white).round(), 21);
    expect(contrastRatio(Colors.white, Colors.white).round(), 1);
  });

  test('shadeOf keeps the hue and moves the lightness', () {
    final darker = shadeOf('7C5CFF', -0.14);
    final hex = normalizeHex(darker);
    expect(hex, isNotNull);
    final before = HSLColor.fromColor(const Color(0xFF7C5CFF));
    final after = HSLColor.fromColor(Color(int.parse('FF$hex', radix: 16)));
    expect(after.lightness, lessThan(before.lightness));
    expect((after.hue - before.hue).abs() < 2, isTrue);
    expect(shadeOf('nope', -0.1), 'nope');
  });

  testWidgets('the dialog hands back the hex the owner typed', (tester) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await showCustomColorDialog(context, initial: '7C5CFF');
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('لون مخصص'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('custom_color_hex')), '0EA5E9');
    await tester.pump();
    await tester.tap(find.byKey(const Key('custom_color_use')));
    await tester.pumpAndSettle();
    expect(picked, '0EA5E9');
  });

  testWidgets('a low-contrast colour is called out', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showCustomColorDialog(context, initial: '7A7A7A'),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('التباين ضعيف'), findsOneWidget);
  });
}
