import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/pages/templates_page.dart';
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

/// The cards the wheel turns through: every template but the blank start,
/// which is the button under it.
List<AppTemplate> _wheel() => AppTemplate.carousel;

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('«تطبيق جديد» opens the wheel, centred card picked', (
    tester,
  ) async {
    await _open(tester);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashTemplatePage(features: features, store: store),
      ),
    );
    await tester.pumpAndSettle();

    final wheel = _wheel();
    // The route draws the same step the wizard does, not an older picker.
    expect(find.byType(TemplateStep), findsOneWidget);

    // The carousel opens on its middle card, and that card is the pick: the
    // dashboard's own note says so without anyone tapping a card. The
    // neighbours carry only their name.
    final centred = wheel[1];
    expect(find.text(centred.blurb), findsOneWidget);
    expect(find.textContaining('القالب المختار'), findsOneWidget);
    for (final t in wheel.where((t) => t.id != centred.id)) {
      expect(find.text(t.blurb), findsNothing, reason: t.id);
    }

    // The counter counts the wheel, and the blank start is not a card in it.
    final counter = tester.widget<Text>(
      find.byKey(const Key('template.counter')),
    );
    expect(
      counter.data,
      '${dashDigits('2')} من ${dashDigits('${wheel.length}')}',
    );
    expect(find.text(AppTemplate.blank.title), findsNothing);
    expect(find.byKey(const Key('template.blank')), findsOneWidget);

    // The wheel holds only the templates the platform can build, each with
    // its own line: a type with no preset is not a choice at all.
    expect(wheel.map((t) => t.id).toList(), [
      'store',
      'restaurant',
      'bookings',
      'pharmacy',
      'clinic',
    ]);
    for (final t in wheel) {
      expect(t.title.isNotEmpty, isTrue, reason: t.id);
      expect(t.blurb.isNotEmpty, isTrue, reason: t.id);
      expect(t.available, isTrue, reason: t.id);
    }
    store.dispose();
  });

  testWidgets('the wheel carries its pick into المميزات', (tester) async {
    await _open(tester);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashTemplatePage(features: features, store: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('القالب المختار'), findsOneWidget);

    // It opens on a type the platform builds, so «التالي» is live, and no card
    // in the wheel is a type that cannot be built.
    expect(find.text('هذا النوع قريبًا'), findsNothing);
    expect(find.byKey(Key('template.pick.${_wheel()[1].id}')), findsOneWidget);

    await tester.tap(find.text('التالي — المميزات'));
    await tester.pumpAndSettle();
    // The next screen is المميزات, and its own next step is الهوية والاسم.
    expect(find.text('التالي — الهوية والاسم'), findsOneWidget);
    // Its rows come from the catalog: the template's own features are picked.
    expect(find.byType(DashTick), findsWidgets);
    store.dispose();
  });

  testWidgets('«ابدأ من الصفر» under the wheel picks the blank template', (
    tester,
  ) async {
    await _open(tester);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final features = await _features();
    await tester.pumpWidget(
      MaterialApp(
        home: DashTemplatePage(features: features, store: store),
      ),
    );
    await tester.pumpAndSettle();

    // The dashboard body scrolls, so the button under the wheel is reachable.
    final blank = find.byKey(const Key('template.blank'));
    await tester.ensureVisible(blank);
    await tester.pumpAndSettle();
    await tester.tap(blank);
    await tester.pump();
    // The blank template is the one with every component open, so the wizard
    // can carry on from here.
    expect(find.textContaining(AppTemplate.blank.title), findsWidgets);
    store.dispose();
  });
}
