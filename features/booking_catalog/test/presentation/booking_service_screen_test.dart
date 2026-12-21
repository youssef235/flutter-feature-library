import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The service screen's hero carries a back control drawn as a bare icon.
/// It used to have no name at all, so a screen reader announced nothing.
void main() {
  late EventBus bus;
  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  Future<void> pump(WidgetTester tester, String id) async {
    final cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingServiceScreen(),
        ),
      ),
    );
    await tester.runAsync(() => cubit.openService(id));
    await tester.pump();
  }

  testWidgets('the hero back control is a button named رجوع', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, 'bsvc-haircut');

    expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the hero carries no heart that does nothing', (tester) async {
    await pump(tester, 'bsvc-haircut');

    expect(find.byIcon(Icons.favorite_border), findsNothing);
    expect(find.byIcon(Icons.favorite), findsNothing);
  });
}
