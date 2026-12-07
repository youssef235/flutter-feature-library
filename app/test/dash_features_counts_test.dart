import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/templates.g.dart';
import 'package:banna_app/ui/dash/features_page.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

Future<AuthFeature> _auth() async {
  final kv = InMemoryKeyValueStore();
  kv.write(
    AuthCubit.sessionKey,
    '{"userId":"user-1","email":"y@b.app","displayName":"ي","token":"a.b.c"}',
  );
  final auth = AuthFeature()
    ..init(FeatureContext(eventBus: EventBus(), storage: kv));
  await auth.cubit.restoreSaved();
  return auth;
}

/// The number above the rows has to be the number of rows that are on. Every
/// case here reads the same two things off the screen and compares them.
void main() {
  Future<Widget> page(WidgetTester tester, List<String>? start) async {
    MidnightThemeConfig.reset();
    MidnightThemeConfig.light = true;
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = MemoryAppsApi();
    await api.create(
      'user-1',
      name: 'مطعم',
      settings: {
        'template': 'restaurant',
        'features': ['auth', 'catalog', 'cart', 'addresses'],
      },
    );
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    final auth = await tester.runAsync(_auth);
    addTearDown(store.dispose);
    return MaterialApp(
      theme: Midnight.theme(MidnightTint.platform),
      home: DashFeaturesPage(
        features: <FeatureModule>[
          auth!,
          for (final id in componentInfo.keys)
            if (id != 'auth') _Stub(id),
        ],
        store: store,
        template: restaurantTemplate,
        initialComponents: start,
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  String counter(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .firstWhere((s) => s.contains('في التطبيق'), orElse: () => '');

  void check(WidgetTester tester) {
    // The cards mark a picked feature with a tick; the footer word «مضاف»
    // went away with the reference redesign, the tick did not.
    final on = find.byType(DashTick).evaluate().length;
    final line = counter(tester);
    expect(line, isNotEmpty);
    expect(line.split(' ').first, dashDigitsOf(on), reason: line);
  }

  testWidgets('a template start counts every row it turns on', (tester) async {
    await tester.pumpWidget(await page(tester, null));
    await settle(tester);
    check(tester);
    // The chips are the groups, and they add up to «الكل»: one group each.
    final chips = tester.widgetList<DashChip>(find.byType(DashChip)).toList();
    final all = chips.firstWhere((c) => c.label == 'الكل').count;
    expect(
      chips.where((c) => c.label != 'الكل').fold<int>(0, (s, c) => s + c.count),
      all,
    );
  });

  testWidgets('an app start counts the four it has', (tester) async {
    await tester.pumpWidget(
      await page(tester, const ['auth', 'catalog', 'cart', 'addresses']),
    );
    await settle(tester);
    check(tester);
    expect(find.byType(DashTick).evaluate().length, 4);
  });
}

/// The screen's own digit helper, spelled here so the test does not import
/// the widget's internals just for one conversion.
String dashDigitsOf(int n) => '$n'
    .split('')
    .map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)])
    .join();
