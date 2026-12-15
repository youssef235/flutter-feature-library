import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_requires.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

class _Stub extends FeatureModule {
  _Stub(this.id);
  @override
  final String id;
  @override
  String get title => 'T-$id';
  @override
  Map<String, WidgetBuilder> get routes => const {};
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

void main() {
  _unresolved();
  test('missingRequirements adds what is needed, transitively, once', () {
    expect(missingRequirements(['rating']).toSet(), {
      'orders',
      'cart',
      'catalog',
      'auth',
    });
    expect(missingRequirements(['booking_flow']), ['booking_catalog', 'auth']);
    expect(missingRequirements(['cart', 'catalog']), isEmpty);
    expect(missingRequirements(['auth']), isEmpty);
    expect(missingRequirements(['profile']), ['auth']);
    expect(missingRequirements(['loyalty']).toSet(), {
      'auth',
      'orders',
      'cart',
      'catalog',
    });
  });

  test('every template preset already satisfies its requirements', () {
    for (final t in AppTemplate.all) {
      expect(missingRequirements(t.components), isEmpty, reason: t.id);
    }
  });

  testWidgets('wizard adds a missing requirement before the review', (
    tester,
  ) async {
    final t = AppTemplate.all.firstWhere((t) => t.id == 'store');
    final ids = {...AppTemplate.core, ...t.components};
    tester.view.physicalSize = const Size(390, 8000);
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
    // The components step comes first: turn the catalog off while the cart
    // stays on, then walk the colors and the name to the review.
    await tester.tap(find.text('كتالوج المتجر'));
    await tester.pump();
    await tester.tap(find.textContaining('التالي'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.textContaining('التالي'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byKey(const Key('wizard.name.field')), 'متجري');
    await tester.pump();
    await tester.tap(find.textContaining('التالي'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('أضفنا تلقائيًا'), findsOneWidget);
    // The review names it twice on purpose: once in the "we added it" note and
    // once in the component list the person reads before building.
    expect(find.textContaining('كتالوج المتجر'), findsWidgets);
  });
}

void _unresolved() {
  test('an unresolvable selection throws a message the wizard can show', () {
    expect(
      () => missingRequirements(['not_a_feature']),
      throwsA(
        isA<RequirementsUnresolved>().having(
          (e) => e.message,
          'message',
          allOf(contains('UNKNOWN_FEATURE'), contains('not_a_feature')),
        ),
      ),
    );
  });
}
