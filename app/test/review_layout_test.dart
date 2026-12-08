import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:material_ui/material_ui.dart';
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

/// The review step fills the page: on a wide screen its cards sit in two
/// columns, and on a phone they stack in one. The owner's complaint was a
/// narrow strip with empty space beside it, so both shapes are pinned here.
void main() {
  Future<void> openReview(WidgetTester tester, Size size) async {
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
    await tester.pump(const Duration(milliseconds: 500));
    // Components, then the name, then the review.
    await tester.tap(find.text('التالي').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byKey(const Key('wizard.name.field')), 'متجر ورد');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('التالي').last);
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a wide review puts the cards in two columns', (tester) async {
    await openReview(tester, const Size(1280, 1400));
    final template = tester.getTopLeft(find.byKey(const Key('review_template')));
    final identity = tester.getTopLeft(find.byKey(const Key('review_identity')));
    expect(find.byKey(const Key('review_look')), findsOneWidget);
    expect(identity.dy, template.dy, reason: 'the two cards share one row');
    expect(identity.dx, isNot(template.dx), reason: 'the second column');
  });

  testWidgets('the actions follow the cards instead of the page edge', (
    tester,
  ) async {
    await openReview(tester, const Size(1280, 1400));
    // The taller column decides where the block ends; the actions sit right
    // under it, not pinned to the bottom of a stretched page.
    final last = tester.getBottomLeft(find.byKey(const Key('review_features')));
    final button = tester.getTopLeft(find.text('إنشاء التطبيق'));
    expect(button.dy - last.dy, lessThan(60));
    expect(button.dy, lessThan(1400 * 0.8));
  });

  testWidgets('the look card says the three choices as text', (tester) async {
    await openReview(tester, const Size(1280, 1400));
    final look = find.byKey(const Key('review_look'));
    expect(
      find.descendant(of: look, matching: find.textContaining('IBM Plex')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: look, matching: find.textContaining('افتراضي')),
      findsOneWidget,
    );
  });

  testWidgets('a phone review stacks the cards in one column', (tester) async {
    await openReview(tester, const Size(390, 2400));
    final template = tester.getTopLeft(find.byKey(const Key('review_template')));
    final identity = tester.getTopLeft(find.byKey(const Key('review_identity')));
    expect(identity.dx, template.dx);
    expect(identity.dy, greaterThan(template.dy));
  });
}
