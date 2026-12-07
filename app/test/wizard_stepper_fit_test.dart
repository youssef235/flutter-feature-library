import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

class _Stub extends FeatureModule {
  _Stub(this.id);
  @override
  final String id;
  @override
  String get title => id;
  @override
  Map<String, WidgetBuilder> get routes => const {};
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

/// The wizard stepper is four dots with four Arabic labels in one row. On a
/// 390px phone the row used to ellipsize the long labels ("المكوّنات" showed
/// as "المكو…"), which reads as broken rather than as a stepper.
void main() {
  Future<void> pumpWizard(WidgetTester tester, Size size) async {
    final t = AppTemplate.all.firstWhere((t) => t.id == 'store');
    final ids = {...AppTemplate.core, ...t.components};
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: NewAppWizard(
          features: [for (final id in ids) _Stub(id)],
          store: AppsStore.memory(api: MemoryAppsApi()),
          initial: t,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the step line fits on a 390px phone', (tester) async {
    await pumpWizard(tester, const Size(390, 844));
    // The header shows progress as one line - "الخطوة ٢ من ٥ · الفيتشرز" - not
    // four labels in a row, so that line is what has to fit on a phone.
    final line = find.textContaining('الخطوة');
    expect(line, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(line);
    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: 'the step line is clipped at 390px',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the step line fits on a wide screen too', (tester) async {
    await pumpWizard(tester, const Size(1200, 900));
    final line = find.textContaining('الخطوة');
    expect(line, findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(line);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });
}
