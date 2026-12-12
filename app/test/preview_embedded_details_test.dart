import 'package:app_core/app_core.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/shell/inline_preview.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The preview is always on the details page, as an iframe that makes its own
/// session. The platform stays dark: the page never flips the theme.
void main() {
  late AppsStore store;
  late List<FeatureModule> features;
  late String appId;
  late List<(String, int)> frames;
  late void Function(String) emit;

  Future<void> setup(
    WidgetTester t,
    Size size, {
    AppTemplate template = AppTemplate.restaurant,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    MidnightThemeConfig.reset();
    frames = [];
    PreviewHost.frameBuilder = (ctx, id, attempt, onEvent) {
      frames.add((id, attempt));
      emit = onEvent;
      return Container(
        key: Key('fake.preview.$id.$attempt'),
        color: const Color(0xFFFFFFFF),
      );
    };
    addTearDown(() {
      PreviewHost.frameBuilder = null;
      PreviewHost.loadTimeout = const Duration(seconds: 25);
    PreviewHost.autoRetryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 6),
    ];
      // These tests pin what the panel shows when a preview cannot load at
      // all; the automatic retries have their own test.
      PreviewHost.autoRetryDelays = const [];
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
    final app = await t.runAsync(
      () => store.create(
        name: 'تطبيقي',
        template: template,
        components: const ['auth'],
      ),
    );
    appId = app!.id;
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: appId),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  testWidgets('wide page: the phone is beside the details with no button', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    expect(find.text('معاينة التطبيق'), findsNothing, reason: 'no button');
    expect(find.byKey(const Key('preview.inline')), findsOneWidget);
    expect(find.byKey(const Key('preview.phoneFrame')), findsOneWidget);
    expect(find.byKey(const Key('fake.preview.restaurant.0')), findsOneWidget);
    expect(frames, [('restaurant', 0)], reason: 'one frame per visit');
    final panel = t.getTopLeft(find.byKey(const Key('preview.inline')));
    final title = t.getTopLeft(find.text('تطبيقي').first);
    expect(panel.dx, lessThan(title.dx), reason: 'beside the details (RTL)');
    store.dispose();
  });

  testWidgets('the platform theme is unchanged while a light preview is open', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    expect(find.byKey(const Key('preview.inline')), findsOneWidget);
    expect(MidnightThemeConfig.light, isFalse, reason: 'platform stays dark');
    expect(MidnightThemeConfig.primary, isNull);
    expect(Midnight.bg, const Color(0xFF121110));
    store.dispose();
  });

  testWidgets('loading shows until the frame says ready', (t) async {
    await setup(t, const Size(1500, 1000));
    expect(find.byKey(const Key('preview.loading')), findsOneWidget);
    emit('ready');
    await t.pump();
    expect(find.byKey(const Key('preview.loading')), findsNothing);
    store.dispose();
  });

  testWidgets('a preview that never answers shows an Arabic failure and a '
      'retry that loads a fresh frame', (t) async {
    await setup(t, const Size(1500, 1000));
    PreviewHost.loadTimeout = const Duration(milliseconds: 50);
    PreviewHost.autoRetryDelays = const [];
    // Re-arm with the short timeout through a fresh page.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: appId),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('preview.failed')), findsOneWidget);
    expect(
      find.textContaining('المعاينة محتاجة جلسة التطبيق'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('fake.preview.restaurant.0')), findsNothing);
    PreviewHost.loadTimeout = const Duration(seconds: 25);
    await t.tap(find.byKey(const Key('preview.retry')));
    await t.pump();
    expect(find.byKey(const Key('preview.failed')), findsNothing);
    expect(find.byKey(const Key('fake.preview.restaurant.1')), findsOneWidget);
    store.dispose();
  });

  testWidgets('a slow first load says so instead of a silent spinner', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    expect(find.byKey(const Key('preview.loading')), findsOneWidget);
    expect(find.byKey(const Key('preview.loading.slow')), findsNothing);
    expect(find.text('بنحمل معاينة تطبيقك…'), findsOneWidget);
    await t.pump(PreviewHost.slowHintAfter + const Duration(seconds: 1));
    expect(find.byKey(const Key('preview.loading.slow')), findsOneWidget);
    // Ready clears it.
    emit('ready');
    await t.pump();
    expect(find.byKey(const Key('preview.loading.slow')), findsNothing);
    store.dispose();
  });

  testWidgets('the preview gets the app own colors, not the template look', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    final app = store.byId(appId)!;
    app.settings
      ..['themeMode'] = 'dark'
      ..['primaryColor'] = '#112233'
      ..['secondaryColor'] = '#445566'
      ..['cardColor'] = '#AABBCC'
      ..['backgroundColor'] = '#FFFFFF';
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      MaterialApp(
        home: AppDetailsPage(features: features, store: store, appId: appId),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    final panel = t.widget<EmbeddedPreviewPanel>(
      find.byType(EmbeddedPreviewPanel),
    );
    expect(panel.look, {
      'm': 'dark',
      'p': '112233',
      's': '445566',
      'c': 'AABBCC',
      'b': 'FFFFFF',
      'n': app.name.trim(),
    });
    store.dispose();
  });

  testWidgets('the page gives the frame only a template id, never a token', (
    t,
  ) async {
    await setup(t, const Size(1500, 1000));
    // The frame builder's whole contract is (context, templateId, attempt,
    // onEvent): there is nowhere to pass a token or user data.
    expect(frames.single.$1, 'restaurant');
    store.dispose();
  });

  testWidgets('narrow page: the phone is stacked below the details card', (
    t,
  ) async {
    await setup(t, const Size(500, 3000));
    expect(find.text('معاينة التطبيق'), findsNothing);
    expect(find.byKey(const Key('preview.inline')), findsOneWidget);
    final panel = t.getTopLeft(find.byKey(const Key('preview.inline')));
    final card = t.getTopLeft(find.text('تطبيقي').first);
    expect(panel.dy, greaterThan(card.dy), reason: 'below the details');
    store.dispose();
  });

  testWidgets('narrow page: the frame starts only when the panel is visible', (
    t,
  ) async {
    await setup(t, const Size(500, 500));
    expect(frames, isEmpty, reason: 'below the fold: no frame, no session');
    await t.dragUntilVisible(
      find.byKey(const Key('preview.inline')),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(frames, [('restaurant', 0)]);
    store.dispose();
  });

  testWidgets('the empty template previews the app it is building', (
    t,
  ) async {
    // The empty template has a shell of its own, so its page previews the
    // app's own selection instead of showing the "no preview" note.
    await setup(t, const Size(1500, 1000), template: AppTemplate.blank);
    expect(find.byKey(const Key('preview.inline')), findsOneWidget);
    expect(find.byKey(const Key('preview.none')), findsNothing);
    expect(frames.first, ('blank', 0), reason: 'the template id, not a token');
    store.dispose();
  });

  testWidgets('leaving the page leaves nothing running', (t) async {
    await setup(t, const Size(1500, 1000));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
    expect(find.byKey(const Key('preview.failed')), findsNothing);
    store.dispose();
  });
}
