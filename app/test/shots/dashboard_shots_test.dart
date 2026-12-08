import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/home_screen.dart';
import 'package:banna_app/components_screen.dart';
import 'package:banna_app/dashboard_pages.dart';
import 'package:banna_app/dashboard_shell.dart';
import 'package:banna_app/pages/templates_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_apps_api.dart';

class _Stub extends FeatureModule {
  _Stub(this.id, this.title, {this.screens = 1});
  @override
  final String id;
  @override
  final String title;
  final int screens;
  @override
  Map<String, WidgetBuilder> get routes => {
    for (var i = 0; i < screens; i++)
      '/r$i': (_) => const SizedBox.shrink(),
  };
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

Future<void> _fonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = await File(p).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Alexandria', [
    'assets/fonts/Alexandria-SemiBold.ttf',
    'assets/fonts/Alexandria-Bold.ttf',
  ]);
  await load('IBMPlexSansArabic', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
  ]);
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load('MaterialIcons', [
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

/// Renders the platform's dashboard screens to /tmp/shots.
/// Run with `SHOTS=1 flutter test test/shots/dashboard_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  Future<(AppsStore, List<FeatureModule>, AuthFeature)> pumpHome(
    WidgetTester tester, {
    Size size = const Size(1440, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    final auth = AuthFeature()
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    final features = <FeatureModule>[
      auth,
      for (final id in ['store_catalog', 'store_cart', 'store_payment'])
        _Stub(id, id),
    ];
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: HomeScreen(features: features, store: store),
        ),
      ),
    );
    await tester.runAsync(
      () => auth.cubit.signIn('user@banna.app', 'password123'),
    );
    await tester.pump(const Duration(milliseconds: 120));
    return (store, features, auth);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 120));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> capture(WidgetTester tester, String name) async {
    Directory('/tmp/shots').createSync(recursive: true);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      await File('/tmp/shots/$name.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
    });
  }

  testWidgets('my apps', (tester) async {
    final (store, _, _) = await pumpHome(tester);
    await tester.runAsync(() async {
      await store.create(
        name: 'متجر ورد',
        template: AppTemplate.store,
        components: const ['auth', 'store_catalog', 'store_cart'],
      );
      await store.create(
        name: 'مطعم النخيل',
        template: AppTemplate.restaurant,
        components: const ['auth', 'store_catalog'],
      );
      await store.create(
        name: 'حجز عيادة',
        template: AppTemplate.bookings,
        components: const ['auth'],
      );
    });
    await settle(tester);
    await settle(tester);
    await capture(tester, 'dash_apps');
    store.dispose();
  });

  testWidgets('my apps on a phone', (tester) async {
    final (store, _, _) = await pumpHome(tester, size: const Size(390, 844));
    await tester.runAsync(() async {
      await store.create(
        name: 'متجر ورد',
        template: AppTemplate.store,
        components: const ['auth', 'store_catalog', 'store_cart'],
      );
      await store.create(
        name: 'مطعم النخيل',
        template: AppTemplate.restaurant,
        components: const ['auth', 'store_catalog'],
      );
    });
    await settle(tester);
    await settle(tester);
    await capture(tester, 'dash_apps_phone');
    store.dispose();
  });

  testWidgets('components', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final features = <FeatureModule>[
      _Stub('auth', 'auth', screens: 3),
      _Stub('profile', 'profile', screens: 2),
      _Stub('settings', 'settings', screens: 2),
      _Stub('notifications', 'notifications', screens: 2),
      _Stub('store_catalog', 'store_catalog', screens: 4),
      _Stub('store_cart', 'store_cart', screens: 2),
      _Stub('store_orders', 'store_orders', screens: 3),
      _Stub('catalog', 'catalog', screens: 2),
      _Stub('orders', 'orders', screens: 2),
      _Stub('booking_flow', 'booking_flow', screens: 3),
    ];
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ComponentsScreen(features: features),
        ),
      ),
    );
    await settle(tester);
    await capture(tester, 'dash_components');
  });

  for (final size in const [Size(1440, 900), Size(390, 844)]) {
    testWidgets('app dashboard ${size.width}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      DashboardPages.loader = (features) async => const [
        DashboardPage(id: 'store.orders', collection: 'orders', label: 'الطلبات'),
        DashboardPage(
          id: 'store.products',
          collection: 'products',
          label: 'المنتجات',
        ),
        DashboardPage(
          id: 'store.categories',
          collection: 'categories',
          label: 'الأقسام',
        ),
        DashboardPage(
          id: 'store.coupons',
          collection: 'coupons',
          label: 'الكوبونات',
        ),
      ];
      addTearDown(() => DashboardPages.loader = null);
      MidnightThemeConfig.light = true;
      addTearDown(MidnightThemeConfig.reset);
      final store = AppsStore.memory(api: MemoryAppsApi());
      store.bindUser('u1');
      final app = await tester.runAsync(
        () => store.create(
          name: 'متجر ورد',
          template: AppTemplate.store,
          components: const ['auth', 'store_catalog', 'store_orders'],
        ),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('shot'),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: Midnight.theme(MidnightTint.violet),
            home: DashboardShell(app: store.byId(app!.id)!),
          ),
        ),
      );
      await settle(tester);
      await capture(
        tester,
        'dash_inapp_${size.width.toInt()}',
      );
      store.dispose();
    });
  }

  testWidgets('templates', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppsStore.memory(api: MemoryAppsApi());
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TemplateStep(
                selected: null,
                onPick: (_) {},
                onContinue: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await capture(tester, 'dash_templates');
    store.dispose();
  });
}
