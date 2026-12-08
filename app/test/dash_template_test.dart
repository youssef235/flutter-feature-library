import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/templates.g.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/dash/template_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

const _token =
    'eyJhbGciOiJub25lIn0.eyJzdWIiOiJ1c2VyLTEiLCJleHAiOjQxMDI0NDQ4MDB9.';

Future<List<FeatureModule>> _features() async {
  final kv = InMemoryKeyValueStore();
  kv.write(
    AuthCubit.sessionKey,
    jsonEncode({
      'userId': 'user-1',
      'email': 'youssef@banna.app',
      'displayName': 'يوسف نادر',
      'token': _token,
    }),
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return <FeatureModule>[auth];
}

void main() {
  testWidgets('the picker shows the cards the preset data gives', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashTemplatePage(features: features, store: store),
      ),
    );
    await tester.pump();
    final cards = builtInTemplates.where((t) => t.inPicker).toList()
      ..sort((a, b) => (a.pickerOrder ?? 0).compareTo(b.pickerOrder ?? 0));
    expect(cards.length, 3);
    for (final t in cards) {
      // The card's own name and three lines come from the preset data.
      expect(find.text(t.pickerName!), findsOneWidget, reason: t.id);
      expect(find.text(t.pickerLines.first), findsOneWidget, reason: t.id);
      expect(t.pickerLines.length, 3, reason: t.id);
      expect(t.pickerBackdrop, isNotNull, reason: t.id);
    }
    // The picker's order is the data's, and the blank template has no card.
    expect(cards.map((t) => t.pickerOrder).toList(), [0, 1, 2]);
    expect(find.text(AppTemplate.blank.title), findsNothing);
    expect(find.text('مفيش قالب مختار'), findsOneWidget);
    store.dispose();
  });

  testWidgets('picking a card carries the template into الفيتشرز', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashTemplatePage(features: features, store: store),
      ),
    );
    await tester.pump();

    // Nothing picked: «التالي» does not move.
    await tester.tap(find.text('التالي — الفيتشرز'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الخطوة'), findsNothing);

    final firstCard = builtInTemplates.firstWhere((t) => t.inPicker);
    await tester.tap(find.text(firstCard.pickerName!));
    await tester.pump();
    expect(find.textContaining('القالب المختار'), findsOneWidget);

    await tester.tap(find.text('التالي — الفيتشرز'));
    await tester.pumpAndSettle();
    // The next screen is الفيتشرز, and its own next step is الهوية.
    expect(find.text('التالي — الهوية'), findsOneWidget);
    // Its rows come from the catalog: the template's own features are picked.
    expect(find.byType(DashTick), findsWidgets);
    store.dispose();
  });

  testWidgets('the plus tile picks the blank template, and is never empty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashTemplatePage(features: features, store: store),
      ),
    );
    await tester.pump();
    // The tile has its own words, not an empty white box.
    expect(find.text('ابنِ بنفسك'), findsOneWidget);
    final tile = find.byKey(const Key('template.picker.blank'));
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pump();
    // Picking it selects the blank template, the one with every component
    // open, so the wizard can carry on from here.
    expect(find.textContaining('القالب المختار'), findsOneWidget);
    expect(find.textContaining('تطبيق فارغ'), findsWidgets);
    store.dispose();
  });
}
