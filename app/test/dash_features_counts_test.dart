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

/// The features screen draws a count above its rows. It has to be the count of
/// the rows that carry «مضاف», or the screen argues with itself.
void main() {
  testWidgets('the counter above the rows equals the rows that are on', (
    tester,
  ) async {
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
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: DashFeaturesPage(
          features: <FeatureModule>[
            auth!,
            for (final id in componentInfo.keys)
              if (id != 'auth') _Stub(id),
          ],
          store: store,
          template: restaurantTemplate,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }

    // The chips are the template's groups, and they must add up to «الكل»:
    // a feature can sit in one group only.
    final chips = tester.widgetList<DashChip>(find.byType(DashChip)).toList();
    final all = chips.firstWhere((c) => c.label == 'الكل').count;
    final groups = chips.where((c) => c.label != 'الكل');
    expect(groups.fold<int>(0, (sum, c) => sum + c.count), all);

    final on = find.text('مضاف').evaluate().length;
    final counter = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((s) => s.endsWith('مختار'), orElse: () => '');
    expect(counter, isNotEmpty);
    final first = counter.split(' ').first;
    expect(first, dashDigits('$on'));
    store.dispose();
  });
}
