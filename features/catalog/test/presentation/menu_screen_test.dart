import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MenuScreen', () {
    testWidgets('renders the header and category items, forwards taps', (
      tester,
    ) async {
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
      expect(find.text('ميلك شيك لوتس'), findsNothing);

      await tester.tap(find.byKey(const Key('catalog.category.cat-drinks')));
      await tester.pump();
      expect(find.text('ميلك شيك لوتس'), findsWidgets);

      await tester.tap(find.byKey(const Key('catalog.item.item-lotus-shake')));
      expect(tapped, ['item-lotus-shake']);
      expect(cubit.state.selection!.item.id, 'item-lotus-shake');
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
  });
}
