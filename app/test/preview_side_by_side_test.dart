import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/build_config.dart';
import 'package:banna_app/shell/inline_preview.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppsStore store;
  late List<FeatureModule> features;
  late String appId;
  var rebuilds = 0;

  Future<void> setup(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    MidnightThemeConfig.reset();
    rebuilds = 0;
    BuildConfig.rebuildHost = () => rebuilds++;
    addTearDown(() {
      BuildConfig.rebuildHost = null;
      PreviewHost.inline = null;
      MidnightThemeConfig.reset();
    });
    PreviewHost.inline = (ctx, id) =>
        Container(key: Key('fake.preview.$id'), color: const Color(0xFFFFFFFF));
    store = AppsStore.memory();
    final auth = AuthFeature()
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    await t.runAsync(() async {
      await auth.cubit.signIn('user@banna.app', 'password123');
    });
    store.bindUser('user-1');
    features = <FeatureModule>[auth];
    final app = await t.runAsync(
      () => store.create(
        name: 'مطعمي',
        template: AppTemplate.restaurant,
        components: const ['auth'],
      ),
    );
    appId = app!.id;
    await t.pumpWidget(
      MaterialApp(
        routes: {
          '/preview/restaurant': (_) =>
              const Scaffold(body: Text('full-screen-preview')),
        },
        home: AppDetailsPage(features: features, store: store, appId: appId),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  testWidgets('wide page: preview opens beside the details, close restores', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    expect(find.byKey(const Key('preview.inline')), findsNothing);
    await t.tap(find.text('معاينة التطبيق'));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('preview.inline')), findsOneWidget);
    expect(find.byKey(const Key('fake.preview.restaurant')), findsOneWidget);
    expect(find.byKey(const Key('preview.phoneFrame')), findsOneWidget);
    expect(find.text('معاينة التطبيق'), findsOneWidget, reason: 'details stay');
    expect(find.text('full-screen-preview'), findsNothing);
    expect(MidnightThemeConfig.light, isTrue, reason: 'platform goes light');

    await t.tap(find.byKey(const Key('preview.close')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('preview.inline')), findsNothing);
    expect(MidnightThemeConfig.light, isFalse);
    expect(MidnightThemeConfig.primary, isNull);
    store.dispose();
  });

  testWidgets('wide page: leaving the page while open restores the theme', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    await t.tap(find.text('معاينة التطبيق'));
    await t.pump(const Duration(milliseconds: 100));
    expect(MidnightThemeConfig.light, isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 100));
    expect(MidnightThemeConfig.light, isFalse);
    store.dispose();
  });

  testWidgets('narrow page: preview is still a full-screen route', (t) async {
    await setup(t, const Size(500, 2400));
    await t.tap(find.text('معاينة التطبيق'));
    await t.pumpAndSettle();
    expect(find.text('full-screen-preview'), findsOneWidget);
    expect(find.byKey(const Key('preview.inline')), findsNothing);
    store.dispose();
  });
}
