/// The header's bag is a shortcut to the host's cart. A page that hides the
/// cart route (a preview whose selection leaves the cart out) drew the bag
/// anyway, and three taps on it did nothing: a dead control on a live store.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(StoreCatalogCubit cubit, {Set<String>? routesOnScreen}) {
  final app = MaterialApp(
    routes: {'/store-cart': (_) => const Text('cart screen')},
    home: BlocProvider.value(
      value: cubit,
      child: const StoreHomeScreen(config: StoreCatalogConfig()),
    ),
  );
  if (routesOnScreen == null) return app;
  return AvailableRoutes(routes: routesOnScreen, child: app);
}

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

  Future<void> pump(WidgetTester tester, {Set<String>? routesOnScreen}) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(cubit, routesOnScreen: routesOnScreen));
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

  testWidgets('a shell that does not show the cart route gets no bag',
      (tester) async {
    // The cubit still names the route, because the host hands the catalog
    // `/store-cart` whichever features the page picked. What decides is
    // whether the shell put that route on screen: measured live 30 Dec 2026,
    // a preview with no cart feature drew the bag and the tap did nothing.
    await pump(tester, routesOnScreen: const {'/home', '/profile'});
    expect(find.byKey(const Key('home.cart')), findsNothing,
        reason: 'a bag whose route this app does not have is a dead control');
  });

  testWidgets('a shell that shows the route keeps the bag working',
      (tester) async {
    await pump(tester, routesOnScreen: const {'/home', '/store-cart'});
    expect(find.byKey(const Key('home.cart')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home.cart')));
    await tester.pumpAndSettle();
    expect(find.text('cart screen'), findsOneWidget);
  });
}
