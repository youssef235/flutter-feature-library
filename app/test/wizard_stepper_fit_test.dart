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
  const labels = ['القالب', 'الاسم', 'المكوّنات', 'المراجعة'];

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

  testWidgets('every stepper label fits on a 390px phone', (tester) async {
    await pumpWizard(tester, const Size(390, 844));
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason: '"$label" is clipped at 390px',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the stepper keeps its labels on a wide screen', (tester) async {
    await pumpWizard(tester, const Size(1200, 900));
    for (final label in labels) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });
}
