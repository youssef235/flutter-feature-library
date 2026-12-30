/// The header's bag is a shortcut to the host's cart. A page that hides the
/// cart route (a preview whose selection leaves the cart out) drew the bag
/// anyway, and three taps on it did nothing: a dead control on a live store.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(StoreCatalogCubit cubit) => MaterialApp(
  routes: {'/store-cart': (_) => const Text('cart screen')},
  home: BlocProvider.value(
    value: cubit,
    child: const StoreHomeScreen(config: StoreCatalogConfig()),
  ),
);

void main() {
  late EventBus bus;
  late StoreCatalogCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: bus,
      cartRoute: '/store-cart',
    );
  });
  tearDown(() => bus.dispose());

  Future<void> pump(WidgetTester tester) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit));
    await tester.pumpAndSettle();
  }

  testWidgets('the bag opens the cart the host named', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('home.cart')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home.cart')));
    await tester.pumpAndSettle();
    expect(find.text('cart screen'), findsOneWidget);
  });

  testWidgets('no cart route, no bag', (tester) async {
    cubit.clearCartRoute();
    await pump(tester);
    expect(find.byKey(const Key('home.cart')), findsNothing,
        reason: 'the bag was drawn with no route to open');
  });
}
