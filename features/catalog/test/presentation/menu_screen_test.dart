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
    testWidgets('a dish card is a named button with named actions', (
      tester,
    ) async {
      // Measured on the live restaurant template: each card reached the tree
      // as an unnamed group plus two unnamed buttons, so a reader could not
      // open the dish, add it, or favourite it.
      final handle = tester.ensureSemantics();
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
      await tester.pump();

      expect(find.bySemanticsLabel(RegExp('^افتح برجر كلاسيك')), findsWidgets);
      expect(
        find.bySemanticsLabel(RegExp('ضيف برجر كلاسيك للسلة')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp('ضيف برجر كلاسيك للمفضلة')),
        findsWidgets,
      );
      handle.dispose();
    });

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
      // The home opens on the whole menu, like the store home: a dish from
      // another section is on it before any tab is tapped.
      expect(find.text('شاورما عربي'), findsWidgets);

      // Tapping a section narrows the list to it…
      await tester.tap(find.byKey(const Key('catalog.category.cat-drinks')));
      await tester.pump();
      expect(find.text('ميلك شيك لوتس'), findsWidgets);

      // …and "الكل" brings the whole menu back.
      await tester.tap(find.byKey(const Key('catalog.category.all')));
      await tester.pump();
      expect(find.text('برجر كلاسيك'), findsWidgets);
      expect(cubit.state.isAllCategories, isTrue);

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
      expect(find.text('لا توجد أصناف في هذا القسم بعد.'), findsOneWidget);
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
      // The whole menu is on the home, so a drink and a burger are both
      // there; the search must narrow both from any tab.
      expect(find.text('شاورما عربي'), findsWidgets);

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

      expect(find.text('لا يوجد صنف بهذا الاسم.'), findsOneWidget);
    });

    testWidgets('the home shows the owner\'s offers and newest dishes', (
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

      // The sample menu carries two dishes the owner put on offer and two he
      // marked as newly added, so both shelves are on the home.
      expect(find.text('أضيف حديثًا'), findsOneWidget);
      expect(find.text('خصومات'), findsOneWidget);
      expect(
        find.byKey(const Key('catalog.deal.item-double-cheese')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('catalog.new.item-shawarma-arabi')),
        findsOneWidget,
      );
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

    testWidgets('a dish on offer shows what it costs and what it cost', (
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

      // دبل تشيز برجر: ١٢٥ دلوقتي و١٥٠ قبل الخصم، والاتنين مكتوبين.
      expect(find.text(AppMoney.price(125)), findsWidgets);
      expect(find.text(AppMoney.price(150)), findsWidgets);
    });

    testWidgets('the order chips put the cheapest dish first', (tester) async {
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

      await tester.tap(find.byKey(const Key('catalog.sort.cheapest')));
      await tester.pump();

      expect(cubit.state.sort, CatalogSort.cheapest);
      expect(cubit.state.sortedItems.first.id, 'item-cheese-fries');

      await tester.tap(find.byKey(const Key('catalog.sort.dearest')));
      await tester.pump();
      expect(cubit.state.sortedItems.first.id, 'item-double-cheese');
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
