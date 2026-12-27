import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/wizard/component_picker.dart';
import 'package:banna_app/ui/dash/shell.dart';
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

Future<void> _openComponents(WidgetTester tester, {Set<String> extra = const {}}) async {
  final t = AppTemplate.all.firstWhere((t) => t.id == 'store');
  final ids = {...AppTemplate.core, ...t.components, ...extra};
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
  // With a template already chosen the wizard opens straight on the components
  // step; the app name is only asked for right before the review.
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('search narrows the component list and shows an empty state', (
    tester,
  ) async {
    await _openComponents(tester);
    expect(find.byKey(const Key('component-search')), findsOneWidget);
    final before = find.textContaining('بيضيف:').evaluate().length;
    await tester.enterText(find.byKey(const Key('component-search')), 'سلة');
    await tester.pump();
    final after = find.textContaining('بيضيف:').evaluate().length;
    expect(after, greaterThan(0));
    expect(after, lessThan(before));
    await tester.enterText(find.byKey(const Key('component-search')), 'zzzz');
    await tester.pump();
    expect(find.text('لا يوجد مكوّن بهذا الاسم.'), findsOneWidget);
  });

  testWidgets('the chosen filter shows only components that are on', (
    tester,
  ) async {
    await _openComponents(tester);
    await tester.tap(find.byKey(const Key('component-filter-chosen')));
    await tester.pump();
    final cards = find.textContaining('بيضيف:').evaluate().length;
    expect(cards, greaterThan(0));
    // The mark on a card is the dashboard's 1.4 tick now, not a filled
    // Material circle: one tick per card, and none when nothing is chosen.
    final ticks = find.descendant(
      of: find.byType(ComponentPicker),
      matching: find.byType(DashTick),
    );
    expect(ticks, findsNWidgets(cards));

    await tester.ensureVisible(
      find.byKey(const Key('component-filter-notChosen')),
    );
    await tester.tap(find.byKey(const Key('component-filter-notChosen')));
    await tester.pump();
    expect(ticks, findsNothing);
  });

  testWidgets('components are grouped, counted, and pinned above a bar', (
    tester,
  ) async {
    await _openComponents(tester);
    // Group headings by function, not one flat list.
    expect(find.text('الحسابات والأساسيات'), findsOneWidget);
    expect(find.text('الطلب والدفع'), findsOneWidget);
    // The bar is outside the scroll view and shows the count.
    expect(find.byKey(const Key('wizard-bottom-bar')), findsOneWidget);
    final count = find.byKey(const Key('wizard-selected-count'));
    expect(count, findsOneWidget);
    final before = (tester.widget<Text>(count).data)!;
    // Drop a component nothing depends on: the count goes down.
    await tester.tap(find.byKey(const Key('component-card-store_support')));
    await tester.pump();
    expect(tester.widget<Text>(count).data, isNot(before));
    // A chosen component that needs another marks it as required.
    expect(find.textContaining('مطلوب لـ'), findsWidgets);
  });

  testWidgets(
    'on a desktop the scroll view spans the page, content is capped',
    (tester) async {
      await _openComponents(tester);
      const sidebar = DashShell.sidebarWidth;
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pump(const Duration(milliseconds: 100));
      // The scrollable is as wide as the page the shell gives it (wheel works
      // from anywhere), not the whole window: the sidebar is not its page.
      final page = 1440 - sidebar;
      expect(
        tester.getSize(find.byType(SingleChildScrollView).first).width,
        page,
      );
      // ...while the content column is capped and centred in that page.
      // (the components step is the cards plus the live phone, one block)
      final card = tester.getRect(
        find.byKey(const Key('wizard.emulator.split')),
      );
      expect(card.center.dx, closeTo(page / 2, 1));

      // At 1440 the page is narrower than the cap, so the cap has to be
      // measured where it binds: a 1920 window, page 1676.
      tester.view.physicalSize = const Size(1920, 1000);
      await tester.pump(const Duration(milliseconds: 100));
      final wide = tester.getRect(
        find.byKey(const Key('wizard.emulator.split')),
      );
      // 1200 is the platform's approved content width (puiGutter maxWidth).
      expect(wide.width, closeTo(1200, 1));
      expect(wide.center.dx, closeTo((1920 - sidebar) / 2, 1));
    },
  );

  testWidgets(
    'the components step shows a live phone beside the cards on a desktop and a button on a phone',
    (tester) async {
      await _openComponents(tester);
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('preview.inline')), findsOneWidget);
      expect(find.byKey(const Key('wizard.emulator.open')), findsNothing);
      tester.view.physicalSize = const Size(420, 900);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('wizard.emulator.open')), findsOneWidget);
      expect(find.byKey(const Key('preview.inline')), findsNothing);
    },
  );
  testWidgets('a feature the platform switched off is never offered', (
    tester,
  ) async {
    // darkModeEnabled is false (platform_flags.dart): the wizard drops
    // theme_mode before creating, so the card must not be offered either.
    await _openComponents(tester);
    await tester.enterText(
      find.byKey(const Key('component-search')),
      'المظهر',
    );
    await tester.pump();
    expect(find.text('لا يوجد مكوّن بهذا الاسم.'), findsOneWidget);
    expect(find.textContaining('المظهر (فاتح / داكن)'), findsNothing);
  });

  testWidgets('the in-app admin dashboard is never offered', (tester) async {
    // adminFeatureEnabled is false (platform_flags.dart): a generated app has
    // no admin feature, so the wizard must not offer a card that vanishes.
    await _openComponents(tester, extra: const {'admin'});
    await tester.enterText(
      find.byKey(const Key('component-search')),
      'admin',
    );
    await tester.pump();
    expect(find.text('لا يوجد مكوّن بهذا الاسم.'), findsOneWidget);
    expect(find.textContaining('بيضيف:'), findsNothing);
  });
}
