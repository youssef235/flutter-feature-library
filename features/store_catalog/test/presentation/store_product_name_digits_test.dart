/// A product's name is the server's words: in an English app its digits are
/// English too, so «آيفون ١٥ برو» reads «آيفون 15 برو» on a card.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

const _product = StoreProduct(
  id: 'sp-1',
  categoryId: 'scat-phones',
  name: 'آيفون ١٥ برو',
  brand: 'أبل',
  description: 'شاشة ٦.١ بوصة',
  price: 45000,
  rating: 4.8,
  ratingCount: 120,
  soldCount: 40,
);

/// A store whose home carries one product and one department, nothing else.
final class _OneProductHome implements StoreCatalogRepository {
  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'ستايل هب',
    categories: const [
      StoreCategory(
        id: 'scat-phones',
        name: 'موبايلات ٢٠٢٥',
        subtitle: 'آيفون ١٥ وأندرويد',
        productCount: 12,
      ),
    ],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [],
    featuredProducts: const [_product],
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async =>
      const [_product];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets("a product name takes the app's digits", (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = StoreCatalogCubit(
      repository: _OneProductHome(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.load());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((d) => d.isNotEmpty)
        .toList();
    expect(texts, isNotEmpty);
    for (final text in texts) {
      for (final digit in _arabicIndic) {
        expect(
          text.contains(digit),
          isFalse,
          reason: '«$text» still shows the Arabic-Indic digit $digit',
        );
      }
    }
  });

  testWidgets("a department's name and line take the app's digits", (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = StoreCatalogCubit(
      repository: _OneProductHome(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.load());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCategoriesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((d) => d.isNotEmpty)
        .toList();
    expect(texts, isNotEmpty);
    for (final text in texts) {
      for (final digit in _arabicIndic) {
        expect(
          text.contains(digit),
          isFalse,
          reason: '«$text» still shows the Arabic-Indic digit $digit',
        );
      }
    }
  });
}
