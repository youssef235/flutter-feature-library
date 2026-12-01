import 'package:banna_app/ui/platform_features.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget Function(void Function(PlatformFeature)) section) =>
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: SingleChildScrollView(
            child: section(
              (f) => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlatformFeaturePage(feature: f),
                ),
              ),
            ),
          ),
        ),
      ),
    );

Future<void> _openAndCheck(WidgetTester t, PlatformFeature f) async {
  await t.tap(find.byKey(Key('platform.${f.id}')));
  await t.pumpAndSettle();
  expect(find.text(f.title), findsWidgets);
  expect(find.text('بيانات مثال'), findsOneWidget);
  expect(find.text(f.actions.first), findsOneWidget);
  expect(find.byKey(const Key('platform.owner_note')), findsOneWidget);
  // A real action is not connected: it says so instead of pretending.
  await t.tap(find.byKey(const Key('platform.action.0')));
  await t.pumpAndSettle();
  expect(find.textContaining('غير موصّل'), findsOneWidget);
  await t.tap(find.text('تمام'));
  await t.pumpAndSettle();
  await t.tap(find.byKey(const Key('platform.back')));
  await t.pumpAndSettle();
  expect(find.byKey(Key('platform.${f.id}')), findsOneWidget);
}

void main() {
  test('every delivery and platform item the product promises is listed', () {
    expect(platformFeatures.map((f) => f.id).toSet(), {
      'apk',
      'aab',
      'signing-key',
      'source',
      'dashboard',
      'web',
      'ios',
      'erp',
      'crm',
    });
  });

  test(
    'mobile outputs are delivery, web/iOS/ERP/CRM are future capabilities',
    () {
      expect(deliveryFeatures.map((f) => f.id).toSet(), {
        'apk',
        'aab',
        'signing-key',
        'source',
        'dashboard',
      });
      expect(futureFeatures.map((f) => f.id).toSet(), {
        'web',
        'ios',
        'erp',
        'crm',
      });
      for (final f in futureFeatures) {
        expect(f.status, 'قريبًا');
      }
    },
  );

  for (final f in deliveryFeatures) {
    testWidgets('${f.id}: delivery page of the app, sample data', (t) async {
      await t.binding.setSurfaceSize(const Size(1200, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        _host(
          (open) =>
              DeliverySection(appName: sampleAppName, wide: true, onOpen: open),
        ),
      );
      // Only this app's built outputs are listed, never future platforms.
      for (final g in futureFeatures) {
        expect(find.byKey(Key('platform.${g.id}')), findsNothing);
      }
      await _openAndCheck(t, f);
      await t.tap(find.byKey(Key('platform.${f.id}')));
      await t.pumpAndSettle();
      expect(find.textContaining(f.mine), findsWidgets);
      expect(find.textContaining(sampleAppName), findsWidgets);
    });
  }

  for (final f in futureFeatures) {
    testWidgets('${f.id}: separate "coming soon" capability', (t) async {
      await t.binding.setSurfaceSize(const Size(1200, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        _host((open) => PlatformFeaturesSection(wide: true, onOpen: open)),
      );
      for (final g in deliveryFeatures) {
        expect(find.byKey(Key('platform.${g.id}')), findsNothing);
      }
      expect(find.text('قريبًا'), findsWidgets);
      await _openAndCheck(t, f);
    });
  }
}
