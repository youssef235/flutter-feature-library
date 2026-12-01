import 'package:banna_app/ui/platform_features.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host() => MaterialApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: SingleChildScrollView(
        child: PlatformFeaturesSection(
          wide: true,
          onOpen: (f) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PlatformFeaturePage(feature: f),
            ),
          ),
        ),
      ),
    ),
  ),
);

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

  for (final f in platformFeatures) {
    testWidgets('${f.id}: opens a full page marked as sample data', (t) async {
      await t.binding.setSurfaceSize(const Size(1200, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_host());
      await t.tap(find.byKey(Key('platform.${f.id}')));
      await t.pumpAndSettle();
      expect(find.text(f.title), findsWidgets);
      expect(find.text('بيانات مثال'), findsOneWidget);
      expect(find.text(f.actions.first), findsOneWidget);
      // A real action is not connected: it says so instead of pretending.
      await t.tap(find.byKey(const Key('platform.action.0')));
      await t.pumpAndSettle();
      expect(find.textContaining('غير موصّل'), findsOneWidget);
      await t.tap(find.text('تمام'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('platform.back')));
      await t.pumpAndSettle();
      expect(find.byKey(Key('platform.${f.id}')), findsOneWidget);
    });
  }
}
