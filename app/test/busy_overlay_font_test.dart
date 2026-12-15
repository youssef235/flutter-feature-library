import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/ui/busy_overlay.dart';

void main() {
  // The overlay is a sibling of the page inside a Stack, so it has no Material
  // or Scaffold above it. Its text must still name an Arabic family of its own:
  // the ambient default has no family, and the engine's Latin-only fallback
  // draws Arabic as boxes.
  testWidgets('busy overlay text names an Arabic family itself', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Stack(children: [SizedBox(), BusyOverlay(title: 'جاري إنشاء تطبيقك، برجاء الانتظار')]),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final title = tester.renderObject<RenderParagraph>(find.byKey(const Key('busy.title')));
    final note = tester.renderObject<RenderParagraph>(find.byKey(const Key('busy.note')));
    // ignore: avoid_print
    print('EFFECTIVE title.fontFamily=${title.text.style?.fontFamily} note.fontFamily=${note.text.style?.fontFamily}');
    expect(title.text.style?.fontFamily, 'Alexandria');
    expect(note.text.style?.fontFamily, 'Alexandria');
  });
}
