import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart' show AppTemplate, AppsStore;
import 'package:banna_app/shell/inline_preview.dart';

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// A preview panel that is handed a different app, template or feature set
/// must load it. The frame is an iframe whose address is set once, when it is
/// created: a panel that kept its old frame showed the previous app's shell
/// under the new app's name (the store app that drew the bookings home), and
/// the owner saw the wrong app while the platform said it was his.
void main() {
  late AppsStore store;
  late List<FeatureModule> features;
  late List<(String, int)> frames;

  Future<void> setup(WidgetTester t) async {
    t.view.physicalSize = const Size(1500, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    MidnightThemeConfig.reset();
    frames = [];
    PreviewHost.frameBuilder = (ctx, id, attempt, onEvent) {
      frames.add((id, attempt));
      return Container(
        key: Key('fake.preview.$id.$attempt'),
        color: const Color(0xFFFFFFFF),
      );
    };
    addTearDown(() {
      PreviewHost.frameBuilder = null;
      MidnightThemeConfig.reset();
    });
    store = AppsStore.memory(api: MemoryAppsApi());
    final auth = AuthFeature()
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    await t.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    store.bindUser('user-1');
    features = <FeatureModule>[auth];
  }

  Future<void> show(WidgetTester t, String appId) async {
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: appId),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  testWidgets('another app of the same template loads its own preview', (
    t,
  ) async {
    await setup(t);
    final first = await t.runAsync(
      () => store.create(
        name: 'المتجر الأول',
        template: AppTemplate.restaurant,
        components: const ['auth'],
      ),
    );
    await show(t, first!.id);
    expect(frames.length, 1);
    expect(frames.single.$1, 'restaurant');

    final second = await t.runAsync(
      () => store.create(
        name: 'المتجر التاني',
        template: AppTemplate.restaurant,
        components: const ['auth', 'booking_catalog'],
      ),
    );
    await show(t, second!.id);

    expect(
      frames.length,
      2,
      reason:
          'the second app is a different app: its preview has to load, not '
          'the first app\'s shell with the new name over it',
    );
  });

  testWidgets('another template loads that template', (t) async {
    await setup(t);
    final first = await t.runAsync(
      () => store.create(
        name: 'مطعم',
        template: AppTemplate.restaurant,
        components: const ['auth'],
      ),
    );
    await show(t, first!.id);
    expect(frames.map((f) => f.$1), ['restaurant']);

    final second = await t.runAsync(
      () => store.create(
        name: 'متجر',
        template: AppTemplate.store,
        components: const ['auth'],
      ),
    );
    await show(t, second!.id);

    expect(frames.map((f) => f.$1), ['restaurant', 'store']);
  });

  testWidgets('the same app rebuilt does not reload the preview', (t) async {
    await setup(t);
    final app = await t.runAsync(
      () => store.create(
        name: 'متجر',
        template: AppTemplate.store,
        components: const ['auth'],
      ),
    );
    await show(t, app!.id);
    await show(t, app.id);
    await show(t, app.id);
    expect(
      frames.length,
      1,
      reason: 'a rebuild of the same app must not restart its preview session',
    );
  });
}
