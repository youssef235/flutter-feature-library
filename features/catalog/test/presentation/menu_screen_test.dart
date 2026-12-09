import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// The home now stacks shelves (newest, most ordered, all dishes), so a
  /// phone-sized test surface would leave the lower ones unbuilt.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  group('MenuScreen', () {
    testWidgets('renders the header and category items, forwards taps', (
      tester,
    ) async {
      useTallScreen(tester);
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);
      final tapped = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: tapped.add),
          ),
        ),
      );

      expect(find.text('مطعم الشرق'), findsWidgets);
      // A dish now shows twice on purpose: once as a "most ordered" card
      // and once as a list row (the reference screen has both).
      expect(find.text('برجر كلاسيك'), findsWidgets);
      expect(find.text('دبل تشيز برجر'), findsWidgets);
      // A dish from another section stays out of the list; the home's
      // "newly added" shelf is a separate thing and may show it.
      expect(find.text('شاورما عربي'), findsNothing);

      await tester.tap(find.byKey(const Key('catalog.category.cat-drinks')));
      await tester.pump();
      expect(find.text('ميلك شيك لوتس'), findsWidgets);

      await tester.tap(find.byKey(const Key('catalog.item.item-lotus-shake')));
      expect(tapped, ['item-lotus-shake']);
      expect(cubit.state.selection!.item.id, 'item-lotus-shake');
    });

    testWidgets('the host cart button sits in the header, and its absence '
        'leaves the header as it was', (tester) async {
      useTallScreen(tester);
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );
      expect(find.byKey(const Key('menu.cart')), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(
              onItemTap: (_) {},
              headerAction: const SizedBox(
                key: Key('menu.cart'),
                width: 40,
                height: 40,
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('menu.cart')), findsOneWidget);
      // It rides in the brand header, next to the restaurant's name.
      expect(
        find.descendant(
          of: find.byKey(const Key('catalog.brand')).first,
          matching: find.byKey(const Key('menu.cart')),
        ),
        findsNothing,
      );
    });

    testWidgets('a category with no items shows a message, not a blank list', (
      tester,
    ) async {
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);
      cubit.selectCategory('cat-none');
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );
      expect(find.text('لسه مفيش أصناف في القسم ده.'), findsOneWidget);
    });

    testWidgets('a feature filling the top slot replaces the delivery strip', (
      tester,
    ) async {
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);
      FeatureSlots.register(
        FeatureSlots.homeTop,
        (_) => const SizedBox(key: Key('slot.strip'), height: 60),
      );
      addTearDown(() => FeatureSlots.unregister(FeatureSlots.homeTop));

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );

      expect(find.byKey(const Key('slot.strip')), findsOneWidget);
      expect(find.byKey(const Key('catalog.default_banner')), findsNothing);
    });

    testWidgets('with nothing in the slot the restaurant keeps its own strip', (
      tester,
    ) async {
      FeatureSlots.unregister(FeatureSlots.homeTop);
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );

      expect(find.byKey(const Key('catalog.default_banner')), findsOneWidget);
    });

    testWidgets('the search box narrows the whole menu, not the open tab', (
      tester,
    ) async {
      useTallScreen(tester);
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );
      // A drink is not in the open burger tab; the search must still find it.
      expect(find.text('شاورما عربي'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('catalog.searchField')),
        'لوتس',
      );
      await tester.pump();

      expect(find.text('نتائج البحث'), findsOneWidget);
      expect(find.text('ميلك شيك لوتس'), findsWidgets);
      expect(find.text('برجر كلاسيك'), findsNothing);

      await tester.enterText(find.byKey(const Key('catalog.searchField')), '');
      await tester.pump();
      expect(find.text('نتائج البحث'), findsNothing);
      expect(find.text('برجر كلاسيك'), findsWidgets);
    });

    testWidgets('a search with no match says so instead of an empty list', (
      tester,
    ) async {
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );
      await tester.enterText(
        find.byKey(const Key('catalog.searchField')),
        'بيتزا',
      );
      await tester.pump();

      expect(find.text('مفيش صنف بالاسم ده.'), findsOneWidget);
    });

    testWidgets('the home shows a newly added section', (tester) async {
      final cubit = CatalogCubit(
        repository: const FakeCatalogRepository(),
        eventBus: EventBus(),
      );
      await cubit.load(FakeCatalogRepository.sampleRestaurantId);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );

      expect(find.text('أضيف حديثًا'), findsOneWidget);
      // No dish carries a price before a discount yet, so the deals shelf
      // stays out instead of rendering an empty section.
      expect(find.text('خصومات'), findsNothing);
    });

    testWidgets('a discounted dish opens the deals section', (tester) async {
      final cubit = CatalogCubit(
        repository: const _DiscountedMenuRepository(),
        eventBus: EventBus(),
      );
      await cubit.load('r1');

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      );

      expect(find.text('خصومات'), findsOneWidget);
      expect(find.byKey(const Key('catalog.deal.item-a')), findsOneWidget);
    });
  });
}

/// One restaurant, one category, four dishes: three full price and one with a
/// price before the discount, so the deals shelf has something to show.
class _DiscountedMenuRepository implements CatalogRepository {
  const _DiscountedMenuRepository();

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async =>
      const RestaurantMenu(
        restaurant: Restaurant(
          id: 'r1',
          name: 'مطعم تجربة',
          cuisines: 'مصري',
          rating: 4.5,
          ratingCount: 100,
          deliveryTime: '30 دقيقة',
          deliveryFee: 10,
        ),
        categories: [MenuCategory(id: 'c1', name: 'أصناف')],
        items: [
          MenuItem(
            id: 'item-a',
            categoryId: 'c1',
            name: 'طبق عليه خصم',
            description: 'طبق',
            price: 60,
            originalPrice: 80,
          ),
          MenuItem(
            id: 'item-b',
            categoryId: 'c1',
            name: 'طبق تاني',
            description: 'طبق',
            price: 70,
          ),
          MenuItem(
            id: 'item-c',
            categoryId: 'c1',
            name: 'طبق تالت',
            description: 'طبق',
            price: 80,
          ),
          MenuItem(
            id: 'item-d',
            categoryId: 'c1',
            name: 'طبق رابع',
            description: 'طبق',
            price: 90,
          ),
        ],
      );
}
