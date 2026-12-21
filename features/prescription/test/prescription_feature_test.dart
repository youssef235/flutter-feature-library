import 'package:app_core/app_core.dart';
import 'package:feature_prescription/feature_prescription.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The module's one route: opened with an order it shows the upload screen
/// for that order, and opened without one it says where to open it from
/// instead of uploading to an order that does not exist.
void main() {
  late EventBus eventBus;

  setUp(() => eventBus = EventBus());
  tearDown(() => eventBus.dispose());

  PrescriptionFeature feature({FakePrescriptionRepository? repository}) {
    final f = PrescriptionFeature(
      pick: () async => null,
      repository: repository ?? FakePrescriptionRepository(),
    );
    f.init(
      FeatureContext(eventBus: eventBus, storage: InMemoryKeyValueStore()),
    );
    return f;
  }

  Future<void> pumpAt(
    WidgetTester tester,
    Object? args, {
    FakePrescriptionRepository? repository,
  }) async {
    final f = feature(repository: repository);
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: PrescriptionFeature.uploadRoute,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: RouteSettings(name: settings.name, arguments: args),
          builder: f.routes[PrescriptionFeature.uploadRoute]!,
        ),
      ),
    );
    await tester.pump();
  }

  test('the route is the screen the orders card opens', () {
    expect(PrescriptionFeature.uploadRoute, '/order-prescription');
    expect(feature().routes.keys, contains('/order-prescription'));
  });

  testWidgets('with an order it is that order’s upload screen', (tester) async {
    await pumpAt(
      tester,
      const PrescriptionUploadArgs(userId: 'u1', number: 'SO-2841'),
    );
    expect(find.text('صورة الروشتة'), findsOneWidget);
    expect(find.textContaining('SO-2841'), findsOneWidget);
    expect(find.byKey(const Key('prescription.no-order')), findsNothing);
  });

  testWidgets('already sent says so before a new photo replaces it', (
    tester,
  ) async {
    await pumpAt(
      tester,
      const PrescriptionUploadArgs(
        userId: 'u1',
        number: 'SO-2841',
        alreadySent: true,
      ),
      repository: FakePrescriptionRepository(hasPrescription: true),
    );
    expect(find.byKey(const Key('prescription.sent')), findsOneWidget);
  });

  testWidgets('without an order it says to open it from the order', (
    tester,
  ) async {
    await pumpAt(tester, null);
    expect(find.byKey(const Key('prescription.no-order')), findsOneWidget);
    expect(find.byKey(const Key('prescription.pick')), findsNothing);
  });
}
