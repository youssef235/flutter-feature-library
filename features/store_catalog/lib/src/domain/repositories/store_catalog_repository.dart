import '../../store_catalog_strings.dart';

import '../entities/store_product.dart';
import '../entities/store_review.dart';

/// Listing sort options (design s3), wire values of the backend StoreSort.
enum StoreSort {
  bestSelling('best_selling'),
  priceDesc('price_desc'),
  newest('newest');

  const StoreSort(this.wire);

  final String wire;

  /// The word on the chip, in the app's own language.
  String label(StoreCatalogStrings strings) => switch (this) {
    StoreSort.bestSelling => strings.sortBestSelling,
    StoreSort.priceDesc => strings.sortPriceDesc,
    StoreSort.newest => strings.sortNewest,
  };
}

/// Read-only store catalog (the sample store ستايل هب).
abstract interface class StoreCatalogRepository {
  Future<StoreHome> home();

  /// One category's products, sorted.
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort);

  /// Every product in the store, sorted. Built from the categories the home
  /// already lists, so it needs no extra backend route: the store can be
  /// browsed in full from any screen that offers "عرض الكل".
  Future<List<StoreProduct>> allProducts(StoreSort sort);

  Future<StoreProduct> product(String productId);

  /// Free-text search over name and brand (design s5), sorted.
  Future<List<StoreProduct>> search(String query, StoreSort sort);

  /// The s13 overview block for one product.
  Future<StoreReviewSummary> reviewSummary(String productId);

  /// The s13 review cards: [filter] is a StoreReviewFilter wire value,
  /// [sizeLabel] the optional مقاس chip ("٤٢").
  /// Writes one review for [productId]. The server answers 403
  /// NOT_PURCHASED when the customer never bought it, and 400
  /// INVALID_RATING when the stars are outside 1..5.
  Future<StoreReview> submitReview(
    String productId, {
    required int stars,
    required String text,
  });

  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  });
}

/// Sorts a merged product list the way the listing's chips promise, so the
/// "all products" view is ordered the same as one category's.
List<StoreProduct> sortProducts(List<StoreProduct> products, StoreSort sort) {
  final list = [...products];
  switch (sort) {
    case StoreSort.bestSelling:
      list.sort((a, b) => b.soldCount.compareTo(a.soldCount));
    case StoreSort.priceDesc:
      list.sort((a, b) => b.price.compareTo(a.price));
    case StoreSort.newest:
      list.sort((a, b) {
        if (a.isNew != b.isNew) return a.isNew ? -1 : 1;
        return b.soldCount.compareTo(a.soldCount);
      });
  }
  return list;
}

/// Domain failure for the store catalog; [message] is user-presentable.
final class StoreCatalogException implements Exception {
  const StoreCatalogException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreCatalogException($code): $message';
}
