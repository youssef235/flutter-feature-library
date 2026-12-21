import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late FakeStoreCatalogRepository repository;
  late StoreCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    repository = FakeStoreCatalogRepository();
    cubit = StoreCatalogCubit(repository: repository, eventBus: eventBus);
  });

  tearDown(() => eventBus.dispose());

  test('load brings the design home bundle', () async {
    await cubit.load();
    final home = cubit.state.home!;
    expect(home.storeName, 'ستايل هب');
    expect(home.categories, hasLength(6));
    expect(home.flashProducts, hasLength(2));
    expect(home.flashProducts.every((p) => p.discountPercent != null), isTrue);
    expect(home.newProducts.every((p) => p.isNew), isTrue);
  });

  test(
    'openCategory sorts best-selling by default, changeSort re-sorts',
    () async {
      final shoes = FakeStoreCatalogRepository.sampleCategories.first;
      await cubit.openCategory(shoes);
      expect(cubit.state.listingProducts.first.id, 'sp-flex-runner');

      await cubit.changeSort(StoreSort.priceDesc);
      expect(cubit.state.listingProducts.first.id, 'sp-trail-pro');
      expect(cubit.state.listingSort, StoreSort.priceDesc);

      await cubit.changeSort(StoreSort.newest);
      expect(cubit.state.listingProducts.first.id, 'sp-cloud-walk');
    },
  );

  test('openProduct loads the detail with the design fields', () async {
    await cubit.openProduct('sp-air-runner');
    final p = cubit.state.selectedProduct!;
    expect(p.name, 'سنيكرز إير رانر');
    expect(p.discountPercent, 32);
    expect(p.sizes, hasLength(6));
  });

  test('an unknown product surfaces a failure state', () async {
    await cubit.openProduct('nope');
    expect(cubit.state.detailStatus, StoreCatalogStatus.failure);
    expect(cubit.state.errorMessage, isNotNull);
  });

  test('addToCart emits StoreProductAddedToCart on the bus', () async {
    await cubit.openProduct('sp-air-runner');
    final added = expectLater(
      eventBus.on<StoreProductAddedToCart>(),
      emits(isA<StoreProductAddedToCart>()),
    );
    cubit.addToCart(sizeLabel: '٤٢', colorLabel: 'بنفسجي ليلي', quantity: 2);
    await added;
  });

  test('search finds the four sneakers and honors the sort', () async {
    await cubit.search('سنيكرز');
    expect(cubit.state.searchResults, hasLength(4));
    expect(
      cubit.state.searchResults.first.soldCount,
      greaterThanOrEqualTo(cubit.state.searchResults.last.soldCount),
    );
    await cubit.search('سنيكرز', sort: StoreSort.priceDesc);
    expect(cubit.state.searchResults.first.price, 2999);
  });

  test('typing waits for a pause instead of one search per letter', () async {
    cubit.searchTyping('س');
    cubit.searchTyping('سن');
    cubit.searchTyping('سنيكرز');
    // Nothing goes out while the fingers are still moving.
    expect(cubit.state.searchQuery, '');
    await Future<void>.delayed(
      StoreCatalogCubit.searchTypingDelay + const Duration(milliseconds: 200),
    );
    expect(cubit.state.searchQuery, 'سنيكرز');
    expect(cubit.state.searchResults, hasLength(4));
  });

  test('a slower earlier query never replaces a newer one', () async {
    repository.searchDelaysMs.addAll([300, 0]);
    final slow = cubit.search('سنيكرز');
    final fast = cubit.search('ساعة');
    await Future.wait([slow, fast]);
    expect(cubit.state.searchQuery, 'ساعة');
    expect(
      cubit.state.searchResults.every((p) => p.name.contains('ساعة')),
      isTrue,
    );
  });

  test('a blank search clears the results', () async {
    await cubit.search('سنيكرز');
    await cubit.search('  ');
    expect(cubit.state.searchResults, isEmpty);
    expect(cubit.state.searchQuery, '');
  });

  test('openSearch builds the chips from the catalog, never empty', () async {
    await cubit.openSearch();
    expect(cubit.state.searchTrends, isNotEmpty);
    expect(cubit.state.searchTrends.length, lessThanOrEqualTo(6));
    for (final chip in cubit.state.searchTrends) {
      await cubit.search(chip);
      expect(cubit.state.searchResults, isNotEmpty, reason: chip);
    }
  });
}
