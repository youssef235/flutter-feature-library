import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/preview_session.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A saved app's preview shows that app or an honest error. It never shows
/// the template's sample data under the owner's app name: the owner built an
/// app with one product and the preview showed a full sample store, which is
/// exactly what made him say the preview and the APK are two different apps.
const String _appId = '5f0c2b1e-9a44-4c1e-8f3a-1122334455aa';

void main() {
  late EventBus bus;
  late List<FeatureModule> features;

  setUp(() {
    PreviewSession.client = null;
    PreviewSession.debugFetchToken = null;
    PreviewSession.userId = null;
    bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    features = <FeatureModule>[
      AuthFeature()..init(ctx),
      CatalogFeature()..init(ctx),
      CartFeature()..init(ctx),
      OrdersFeature()..init(ctx),
      FavoritesFeature()..init(ctx),
      SettingsFeature()..init(ctx),
      ThemeModeFeature()..init(ctx),
    ];
  });

  tearDown(() {
    PreviewSession.client = null;
    PreviewSession.debugFetchToken = null;
    PreviewSession.userId = null;
  });

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('a saved app with no session shows an error, not the template '
      'menu', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      BannaApp(
        eventBus: bus,
        features: features,
        embed: EmbedRoute.parse(
          Uri.parse('https://x.test/#/preview-embed/tpl-restaurant?a=$_appId'),
        ),
      ),
    );
    await settle(t);

    // The app's own preview could not get a session, so it says so.
    expect(find.byKey(const Key('embed.failed')), findsOneWidget);
    // And it never draws the template's sample menu in its place.
    expect(find.text('برجر كلاسيك'), findsNothing);
    expect(find.byType(PreviewShell), findsNothing);
  });

  testWidgets('a template preview before the app exists still shows the '
      'template', (t) async {
    // Tall enough for the restaurant home's shelves plus the full list.
    t.view.physicalSize = const Size(430, 2200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      BannaApp(
        eventBus: bus,
        features: features,
        embed: EmbedRoute.parse(
          Uri.parse('https://x.test/#/preview-embed/tpl-restaurant'),
        ),
      ),
    );
    await settle(t);

    // The wizard has no app yet: the template's own sample data is the
    // honest thing to show there, and the line above it says so.
    expect(find.text('برجر كلاسيك'), findsWidgets);
    expect(find.byKey(const Key('embed.failed')), findsNothing);
  });

  test('a refused session carries the reason the preview shows', () {
    expect(
      PreviewSession.reasonFor(
        const PreviewSessionRefused('السيرفر رفض فتح جلسة المعاينة (رمز 403)'),
      ),
      'السيرفر رفض فتح جلسة المعاينة (رمز 403)',
    );
    expect(
      PreviewSession.reasonFor(const ApiException('x', statusCode: 403)),
      'السيرفر رفض فتح جلسة المعاينة (رمز 403)',
    );
    expect(
      PreviewSession.reasonFor(const ApiException('x', statusCode: 502)),
      'السيرفر بيرجّع خطأ (رمز 502)',
    );
    expect(PreviewSession.reasonFor(StateError('x')), 'لا يوجد اتصال بالسيرفر');
  });

  test('the session-failed message only carries a short reason', () {
    const reason = 'السيرفر رفض فتح جلسة المعاينة (رمز 403)';
    expect(
      EmbedMessage.sessionFailedReasonOf(
        EmbedMessage.sessionFailedMessage(reason),
      ),
      reason,
    );
    expect(
      EmbedMessage.sessionFailedReasonOf({
        'type': 'other',
        'event': EmbedMessage.sessionFailed,
        'reason': reason,
      }),
      isNull,
      reason: 'another page cannot tell this preview anything',
    );
    expect(
      EmbedMessage.sessionFailedReasonOf({
        'type': EmbedMessage.type,
        'event': EmbedMessage.ready,
      }),
      isNull,
    );
    final long = EmbedMessage.sessionFailedReasonOf(
      EmbedMessage.sessionFailedMessage('ا' * 300),
    );
    expect(long, isNotNull);
    expect(long!.length, 120);
  });
}
