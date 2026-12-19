import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/feature_settings_catalog.dart';
import 'package:banna_app/ui/dash/feature_settings_page.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_apps_api.dart';

/// Renders the feature settings page to /tmp/shots.
/// Run with `SHOTS=1 flutter test test/shots/feature_settings_shot_test.dart`.
///
/// The catalog is the shape `tools/gen_feature_settings.py` writes, cut down
/// to four features so the picture shows the real controls (a chosen value, a
/// default value and a locked setting) without a wall of rows.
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
}

const _catalog = '''
{"features":{
 "catalog":{"name":{"ar":"قائمة الطعام","en":"Menu"},"settings":{
   "calories":{"label":{"ar":"السعرات على الصنف","en":"Calories on a dish"},
     "default":"visible","customerEditable":true,
     "options":[{"value":"visible","ar":"ظاهرة","en":"Shown"},
                {"value":"hidden","ar":"مخفية","en":"Hidden"}]},
   "ratings":{"label":{"ar":"التقييمات في المنيو","en":"Ratings on the menu"},
     "default":"visible","customerEditable":true,
     "options":[{"value":"visible","ar":"ظاهرة","en":"Shown"},
                {"value":"hidden","ar":"مخفية","en":"Hidden"}]}}},
 "store_cart":{"name":{"ar":"سلة المتجر","en":"Store cart"},"settings":{
   "free_shipping_threshold":{"label":{"ar":"التوصيل مجاني من","en":"Free delivery from"},
     "default":"5000","customerEditable":true,
     "options":[{"value":"5000","ar":"٥٠٠٠ ج.م","en":"EGP 5,000"},
                {"value":"3000","ar":"٣٠٠٠ ج.م","en":"EGP 3,000"},
                {"value":"0","ar":"من غير حد","en":"No threshold"}]}}},
 "notifications":{"name":{"ar":"الإشعارات","en":"Notifications"},"settings":{
   "grouping":{"label":{"ar":"تجميع الإشعارات","en":"How the inbox groups"},
     "default":"by_day","customerEditable":true,
     "options":[{"value":"by_day","ar":"باليوم","en":"Grouped by day"},
                {"value":"flat","ar":"قائمة واحدة","en":"One list"}]}}},
 "profile":{"name":{"ar":"الملف الشخصي","en":"Profile"},"settings":{
   "editable_fields":{"label":{"ar":"العميل يعدّل إيه في بياناته","en":"What a customer can edit"},
     "default":"full","customerEditable":true,
     "options":[{"value":"name_only","ar":"الاسم بس","en":"Name only"},
                {"value":"name_and_phone","ar":"الاسم والموبايل","en":"Name and phone"},
                {"value":"full","ar":"كل الحقول","en":"Every field"}]},
   "avatar":{"label":{"ar":"صورة البروفايل","en":"Profile picture"},
     "default":"enabled","customerEditable":false,
     "options":[{"value":"enabled","ar":"مفعّل","en":"Enabled"},
                {"value":"disabled","ar":"مقفول","en":"Off"}]}}}
}}
''';

void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_fonts);

  // The dashboard is phone-first for the owner and desktop for the office, so
  // the page is shot at both widths: the card must carry its content in each,
  // with no half-empty card on either.
  Future<void> shoot(WidgetTester tester, Size size, String name) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppProject(
      id: 'app-1',
      name: 'مطعم الشرق',
      templateId: 'restaurant',
      components: const [
        'catalog',
        'store_cart',
        'notifications',
        'profile',
      ],
      createdAt: 0,
      // The owner already chose two values; the rest sit on their defaults.
      settings: const {
        'featureSettings': {
          'catalog': {'calories': 'hidden'},
          'store_cart': {'free_shipping_threshold': '3000'},
        },
      },
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(useMaterial3: true),
          home: Builder(
            builder: (context) => Material(
              color: Dash.of(context).bg,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(size.width < 600 ? 16 : 28),
                  child: DashFeatureSettingsPage(
                    t: Dash.of(context),
                    app: app,
                    store: AppsStore.memory(api: MemoryAppsApi()),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump(const Duration(milliseconds: 200));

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

  setUp(() async {
    // The dashboard is light (warm paper look); the tokens read this.
    MidnightThemeConfig.light = true;
    FeatureSettingsCatalog.loader = () async =>
        FeatureSettingsCatalog.parse(_catalog);
  });

  tearDown(() {
    MidnightThemeConfig.light = false;
    FeatureSettingsCatalog.loader = null;
  });

  testWidgets('desktop width', (tester) async {
    await shoot(tester, const Size(1180, 900), 'feature_settings_desktop');
  });

  testWidgets('phone width', (tester) async {
    await shoot(tester, const Size(390, 1000), 'feature_settings_phone');
  });
}
