import '../entities/store_product.dart';
import '../entities/store_review.dart';

/// Listing sort options (design s3), wire values of the backend StoreSort.
enum StoreSort {
  bestSelling('best_selling', 'الأكثر مبيعًا'),
  priceDesc('price_desc', 'السعر ↓'),
  newest('newest', 'الأحدث');

  const StoreSort(this.wire, this.arabicLabel);

  final String wire;
  final String arabicLabel;
}

/// Read-only store catalog (the sample store ستايل هب).
abstract interface class StoreCatalogRepository {
  Future<StoreHome> home();

  /// One category's products, sorted.
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort);

  Future<StoreProduct> product(String productId);

  /// Free-text search over name and brand (design s5), sorted.
  Future<List<StoreProduct>> search(String query, StoreSort sort);

  /// The s5 "ترند دلوقتي" chips.
  Future<List<String>> searchTrends();

  /// The s13 overview block for one product.
  Future<StoreReviewSummary> reviewSummary(String productId);

  /// The s13 review cards: [filter] is a StoreReviewFilter wire value,
  /// [sizeLabel] the optional مقاس chip ("٤٢").
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  });
}

/// Domain failure for the store catalog; [message] is user-presentable.
final class StoreCatalogException implements Exception {
  const StoreCatalogException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreCatalogException($code): $message';
}
