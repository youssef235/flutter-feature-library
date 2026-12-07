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
  testWidgets('the picker shows the templates the data has', (tester) async {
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
    expect(find.text('اختار القالب'), findsOneWidget);
    for (final t in builtInTemplates) {
      expect(find.text(t.title), findsOneWidget, reason: t.id);
    }
    // Every card counts its own data, in Arabic-Indic digits.
    expect(find.textContaining('٢٦ شاشة'), findsOneWidget);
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

    await tester.tap(find.text(builtInTemplates.first.title));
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
}
