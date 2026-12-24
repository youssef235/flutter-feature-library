import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// A menu this test builds itself, so it controls how many dishes it holds.
final class _StubRepository implements CatalogRepository {
  _StubRepository(this.menu);

  final RestaurantMenu menu;

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async => menu;
}

RestaurantMenu _menuWith(int count) => RestaurantMenu(
  restaurant: const Restaurant(
    id: 'r',
    name: 'غالي',
    cuisines: '',
    rating: 0,
    ratingCount: 0,
    deliveryTime: '',
    deliveryFee: 0,
  ),
  categories: const [MenuCategory(id: 'c1', name: 'قسم تجربة')],
  items: [
    for (var i = 0; i < count; i++)
      MenuItem(
        id: 'i$i',
        categoryId: 'c1',
        name: 'صنف $i',
        description: '',
        price: 10.0 * i + 10,
        // The last two are the ones the owner marked as newly added, so the
        // "أضيف حديثًا" shelf has its cards to lay out.
        isNew: i >= count - 2,
      ),
  ],
);

Future<void> _pumpMenu(
  WidgetTester tester,
  int dishCount, {
  Size size = const Size(1280, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final cubit = CatalogCubit(
    repository: _StubRepository(_menuWith(dishCount)),
    eventBus: EventBus(),
  );
  await cubit.load('r');
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: MenuScreen(onItemTap: (_) {}),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  // The owner's menu starts with one dish, and the preview runs on a wide
  // screen: a card that stretches its photo across the whole width is the bug
  // this guards. A dish row keeps a small thumbnail beside its name and price.
  group('MenuScreen layout', () {
    testWidgets('a short menu lists rows, not a full-width photo', (
      tester,
    ) async {
      await _pumpMenu(tester, 1);

      final row = find.byKey(const Key('catalog.item.i0'));
      expect(row, findsOneWidget);
      final size = tester.getSize(row);
      expect(size.height, lessThan(130));
      expect(size.width, lessThan(1200));
    });

    testWidgets('a shelf card keeps its shape on a wide screen', (
      tester,
    ) async {
      await _pumpMenu(tester, 5);

      // The "newest" shelf holds the dishes the owner marked as new.
      final card = find.byKey(const Key('catalog.new.i4'));
      expect(card, findsOneWidget);
      final size = tester.getSize(card);
      expect(size.width, lessThanOrEqualTo(177));
    });

    testWidgets('a phone still gets two columns', (tester) async {
      await _pumpMenu(tester, 5, size: const Size(390, 2400));

      final a = tester.getSize(find.byKey(const Key('catalog.new.i3')));
      final b = tester.getSize(find.byKey(const Key('catalog.new.i4')));
      expect(a.width, b.width);
      expect(a.width, greaterThan(150));
    });
  });
}
