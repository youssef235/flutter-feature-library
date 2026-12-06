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
  await tester.tap(find.text('+ تطبيق جديد'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('تطبيق فارغ'));
  await tester.pump();
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  // The name step is the last one before the review, so walk the components
  // and colors steps first and fill the name right before the review.
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('wizard.name.field')),
    'تطبيقي الجديد',
  );
  await tester.pump();
  await tester.tap(find.text('التالي'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('إنشاء التطبيق'));
  await tester.pumpAndSettle();
  return (store, api, store.apps.single);
}

void main() {
  testWidgets('the build step offers three APK types, ARM selected', (
    tester,
  ) async {
    final (store, api, _) = await _openApp(tester);
    expect(find.byKey(const Key('abi_picker')), findsOneWidget);
    expect(find.textContaining('موبايل ('), findsOneWidget);
    expect(find.textContaining('محاكي ('), findsOneWidget);
    expect(find.textContaining('مجمّعة ('), findsOneWidget);
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastAbi, ApkAbi.arm, reason: 'ARM is the default');
    store.dispose();
  });

  testWidgets('the chosen APK type is the one sent to the build', (
    tester,
  ) async {
    final (store, api, _) = await _openApp(tester);
    await tester.tap(find.byKey(const Key('abi_emulator')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastAbi, ApkAbi.emulator);
    store.dispose();
  });

  testWidgets('universal can be chosen too', (tester) async {
    final (store, api, _) = await _openApp(tester);
    await tester.tap(find.byKey(const Key('abi_universal')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_build')));
    await tester.pump();
    expect(api.lastAbi, ApkAbi.universal);
    store.dispose();
  });
}
