import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_support/feature_support.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The platform preview of a store app shows the same "المزيد" tab as the
/// generated app (settings, theme...), not only the APK host.
void main() {
  testWidgets('the store preview has a المزيد tab listing settings and theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final features = <FeatureModule>[
      AuthFeature()..init(context),
      SettingsFeature()..init(context),
      ThemeModeFeature()..init(context),
    ];
    await tester.pumpWidget(
      BannaApp(
        eventBus: eventBus,
        features: features,
        embed: EmbedRoute.parse(
          Uri.parse('https://x.test/#/preview-embed/tpl-store'),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PreviewShell), findsWidgets);
    // Tab label + the More screen's own title.
    expect(find.text('المزيد'), findsNWidgets(2));
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
  });

  test('restaurant and bookings previews carry the المزيد tab', () {
    // The store's nav is the approved four tabs: its rows live in the account
    // tab instead, and this test is about the templates that keep the tab.
    for (final id in ['restaurant', 'bookings']) {
      expect(
        previewTabs[id]!.map((t) => t.route),
        contains(moreRoute),
        reason: id,
      );
    }
  });

  testWidgets('the restaurant preview reaches settings through المزيد', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final features = <FeatureModule>[
      AuthFeature()..init(context),
      SettingsFeature()..init(context),
      ThemeModeFeature()..init(context),
    ];
    await tester.pumpWidget(
      BannaApp(
        eventBus: eventBus,
        features: features,
        embed: EmbedRoute.parse(
          Uri.parse('https://x.test/#/preview-embed/tpl-restaurant'),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PreviewShell), findsWidgets);
    expect(find.text('المزيد'), findsWidgets);
    expect(find.text('الإعدادات'), findsOneWidget);
  });

  testWidgets(
    'a bare store embed hides the screens of features the template lacks',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final eventBus = EventBus();
      final context = FeatureContext(
        eventBus: eventBus,
        storage: InMemoryKeyValueStore(),
      );
      // The binary carries restaurant and bookings features, but the bare
      // tpl-store URL means the whole STORE template, never the whole
      // platform: their screens stay out of المزيد (live bug: coupons and
      // support showed twice, booking screens showed at all).
      final features = <FeatureModule>[
        AuthFeature()..init(context),
        SettingsFeature()..init(context),
        ThemeModeFeature()..init(context),
        CouponsFeature()..init(context),
        SupportFeature()..init(context),
        BookingSearchFeature()..init(context),
      ];
      await tester.pumpWidget(
        BannaApp(
          eventBus: eventBus,
          features: features,
          embed: EmbedRoute.parse(
            Uri.parse('https://x.test/#/preview-embed/tpl-store'),
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(PreviewShell), findsWidgets);
      expect(find.text('بحث الحجوزات'), findsNothing);
      expect(find.text('الكوبونات'), findsNothing);
      expect(find.text('الدعم'), findsNothing);
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(find.text('المظهر'), findsOneWidget);
    },
  );
}
