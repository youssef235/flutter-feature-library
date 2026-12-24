import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A card that opens its product has to be one button that names the product.
/// It used to be a bare GestureDetector: a group with no role, so the web's
/// accessibility tree showed no way to open the product at all.
void main() {
  late EventBus eventBus;
  late StoreCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Finder productCards() => find.byWidgetPredicate((w) {
    final key = w.key;
    if (key is! ValueKey<String>) return false;
    final value = key.value;
    return value.startsWith('store_card.') &&
        !value.startsWith('store_card.add.') &&
        !value.startsWith('store_card.heart.');
  });

  testWidgets('a product card is a button that names its product', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    // The heart only exists when the app has a favourites screen.
    cubit.canFavorite = true;
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final cards = productCards();
    expect(cards, findsWidgets);
    final node = tester.getSemantics(cards.first);
    expect(
      node.flagsCollection.isButton,
      isTrue,
      reason: 'a card that opens a product is a button',
    );
    expect(
      node.label.trim(),
      isNotEmpty,
      reason: 'the card says which product it opens',
    );
    // The two buttons inside the card are named too: an unnamed button is a
    // control a screen reader cannot describe.
    final addButton = find.byWidgetPredicate((w) {
      final key = w.key;
      return key is ValueKey<String> &&
          key.value.startsWith('store_card.heart.');
    });
    expect(addButton, findsWidgets);
    final heartLabel = tester.getSemantics(addButton.first).label;
    // The heart carries the product's name: a grid of identical
    // «ضيف للمفضلة» buttons named none of the products.
    expect(
      RegExp(r'^(ضيف .+ للمفضلة|شيل .+ من المفضلة)').hasMatch(heartLabel),
      isTrue,
      reason: 'got: $heartLabel',
    );
    handle.dispose();
  });

  testWidgets('a listing card is a button that names its product', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.runAsync(() => cubit.load());
    final category = cubit.state.home!.categories.first;
    await tester.runAsync(() => cubit.openCategory(category));
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreListingScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured live on the category listing: the card was a nameless button
    // under a named group.
    expect(find.bySemanticsLabel(RegExp('افتح ')), findsWidgets);
    handle.dispose();
  });

  testWidgets('a store with no favourites screen shows no heart', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.runAsync(() => cubit.load());
    final category = cubit.state.home!.categories.first;
    await tester.runAsync(() => cubit.openCategory(category));
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreListingScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured on the pharmacy template: the favourites feature is not part of
    // it, so the heart flipped nothing and no screen could show the list.
    expect(cubit.canFavorite, isFalse);
    expect(find.bySemanticsLabel(RegExp('ضيف للمفضلة')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('شيل من المفضلة')), findsNothing);

    // With the feature mounted the heart is back, and it says what it does.
    cubit.canFavorite = true;
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreListingScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('ضيف .+ للمفضلة')), findsWidgets);
    handle.dispose();
  });
}
