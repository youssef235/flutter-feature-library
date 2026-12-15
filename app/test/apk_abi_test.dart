import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/home_screen.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

Future<(AppsStore, MemoryAppsApi, AppProject)> _openApp(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(390, 2800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = MemoryAppsApi();
  final store = AppsStore.memory(api: api);
  final features = <FeatureModule>[
    AuthFeature()..init(
      FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
    ),
  ];
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(features: features, store: store),
    ),
  );
  final auth = features.whereType<AuthFeature>().first;
  await tester.runAsync(() async {
    await auth.cubit.signIn('user@banna.app', 'password123');
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(find.text('تطبيق جديد').first);
  await tester.pumpAndSettle();
  // The template page names its blank start «ابدأ من الصفر»; keep the older
  // label as a fallback so the walk holds either way.
  final blank = find.text('ابدأ من الصفر');
  await tester.tap(
    blank.evaluate().isNotEmpty ? blank : find.text('تطبيق فارغ'),
  );
  await tester.pump();
  // The buttons carry the next step's name now («التالي — المميزات»), so match
  // the prefix, and walk until the name field is on screen.
  for (var i = 0; i < 5; i++) {
    if (find.byKey(const Key('wizard.name.field')).evaluate().isNotEmpty) {
      break;
    }
    await tester.tap(find.textContaining('التالي').last);
    await tester.pumpAndSettle();
  }
  await tester.enterText(
    find.byKey(const Key('wizard.name.field')),
    'تطبيقي الجديد',
  );
  await tester.pump();
  await tester.tap(find.textContaining('التالي').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('إنشاء التطبيق'));
  await tester.pumpAndSettle();
  return (store, api, store.apps.single);
}

void main() {
  testWidgets('one APK type is offered, and it works on any phone', (
    tester,
  ) async {
    final (store, api, _) = await _openApp(tester);
    expect(find.byKey(const Key('abi_picker')), findsOneWidget);
    // The owner reads one choice: a file that installs anywhere. The
    // processor types are behind «خيارات متقدمة» and closed.
    expect(find.text('APK جاهز للتثبيت'), findsOneWidget);
    expect(find.textContaining('بيشتغل على أي موبايل'), findsOneWidget);
    expect(find.byKey(const Key('abi_arm')), findsNothing);
    expect(find.byKey(const Key('abi_emulator')), findsNothing);
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastAbi, ApkAbi.universal, reason: 'universal is the default');
    store.dispose();
  });

  testWidgets('the chosen APK type is the one sent to the build', (
    tester,
  ) async {
    final (store, api, _) = await _openApp(tester);
    // The emulator build is an advanced choice: it has to be asked for.
    await tester.tap(find.byKey(const Key('abi_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('abi_emulator')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastAbi, ApkAbi.emulator);
    store.dispose();
  });

  testWidgets('the smaller ARM build is still there, under the advanced', (
    tester,
  ) async {
    final (store, api, _) = await _openApp(tester);
    await tester.tap(find.byKey(const Key('abi_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('abi_arm')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastAbi, ApkAbi.arm);
    store.dispose();
  });
}
