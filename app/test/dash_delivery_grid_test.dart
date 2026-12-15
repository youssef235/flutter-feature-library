import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/shell/inline_preview.dart';
import 'package:banna_app/ui/dash/app_details_page.dart';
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

/// The delivery grid holds five cards on a 700px column: two per row, so the
/// last one has to take the whole row instead of sitting beside an empty cell.
void main() {
  testWidgets('an odd card count gives the last card the full row', (
    tester,
  ) async {
    MidnightThemeConfig.reset();
    MidnightThemeConfig.light = true;
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final api = MemoryAppsApi();
    final created = await api.create(
      'user-1',
      name: 'مطعم',
      settings: {
        'template': 'restaurant',
        'features': ['auth', 'catalog'],
      },
    );
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    final auth = await tester.runAsync(_auth);
    addTearDown(store.dispose);
    await store.load();
    final app = store.byId(created.id)!;
    // An iOS build, so the iOS card is part of the row: that card only shows
    // when the build targets iOS.
    app.build = AppBuild(
      buildId: 'b-1',
      appId: app.id,
      status: BuildStatus.success,
      target: BuildTarget.ios,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: DashAppDetailsPage(
          store: store,
          features: <FeatureModule>[
            auth!,
            for (final id in componentInfo.keys)
              if (id != 'auth') _Stub(id),
          ],
          appId: app.id,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Seven cards now (التطبيق, APK, AAB, لوحة التحكم, المصدر, iOS, مفتاح
    // التوقيع), so the last one takes both columns; the odd-count rule is
    // pinned by the unit test below.
    final widths = find
        .ancestor(of: find.text('iOS'), matching: find.byType(SizedBox))
        .evaluate()
        .map((e) => (e.renderObject! as RenderBox).size.width)
        .toList();
    expect(widths, contains(342.0));
    final lastWidths = find
        .ancestor(
          of: find.text('مفتاح التوقيع'),
          matching: find.byType(SizedBox),
        )
        .evaluate()
        .map((e) => (e.renderObject! as RenderBox).size.width)
        .toList();
    expect(lastWidths, contains(700.0));
    // The app's own dashboard sits with the files, and its address is on the
    // page the owner is looking at.
    expect(find.byKey(const Key('delivery.dashboard')), findsOneWidget);
    expect(find.byKey(const Key('dash_admin_link')), findsOneWidget);
  });

  test('an odd count gives the last card the full row', () {
    // Three and five leave the last card alone on its row: it takes both
    // columns. Four and six fill both rows, so every card is one column.
    for (final count in [3, 5]) {
      expect(
        deliveryCardWidth(count: count, index: count - 1, narrow: false),
        700,
      );
      expect(deliveryCardWidth(count: count, index: 0, narrow: false), 342);
    }
    for (final count in [4, 6]) {
      for (var i = 0; i < count; i++) {
        expect(deliveryCardWidth(count: count, index: i, narrow: false), 342);
      }
    }
    // A phone stacks every card full width.
    expect(deliveryCardWidth(count: 3, index: 2, narrow: true), isNull);
  });

  testWidgets('«افتح» opens the app itself, not the page that manages it', (
    tester,
  ) async {
    MidnightThemeConfig.reset();
    MidnightThemeConfig.light = true;
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The panel asks the server for a preview session; the test supplies the
    // frame instead of the iframe.
    PreviewHost.frameBuilder = (ctx, id, attempt, onEvent) =>
        const SizedBox.shrink();
    addTearDown(() => PreviewHost.frameBuilder = null);

    final api = MemoryAppsApi();
    final created = await api.create(
      'user-1',
      name: 'مطعم',
      settings: {
        'template': 'restaurant',
        'features': ['auth', 'catalog'],
      },
    );
    final store = AppsStore.memory(api: api)..bindUser('user-1');
    final auth = await tester.runAsync(_auth);
    addTearDown(store.dispose);
    await store.load();
    final app = store.byId(created.id)!;
    app.build = AppBuild(
      buildId: 'b-1',
      appId: app.id,
      status: BuildStatus.success,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: DashAppDetailsPage(
          store: store,
          features: <FeatureModule>[
            auth!,
            for (final id in componentInfo.keys)
              if (id != 'auth') _Stub(id),
          ],
          appId: app.id,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // The card that says «افتح» opens the app; the dashboard card says what
    // it opens instead of borrowing the same word.
    expect(find.byKey(const Key('delivery.open_app')), findsOneWidget);
    expect(find.text('افتح اللوحة'), findsOneWidget);
    await tester.tap(find.text('افتح'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('app_preview.panel')), findsOneWidget);
  });
}
