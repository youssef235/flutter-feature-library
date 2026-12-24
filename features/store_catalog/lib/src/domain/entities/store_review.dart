import '../../store_catalog_strings.dart';

/// One product review card (design s13).
final class StoreReview {
  const StoreReview({
    required this.id,
    required this.author,
    required this.sizeLabel,
    required this.stars,
    required this.text,
    required this.helpfulCount,
    required this.hasPhoto,
    required this.ago,
    this.storeReply,
  });

  final String id;
  final String author;

  /// "٤٢".
  final String sizeLabel;
  final int stars;
  final String text;
  final int helpfulCount;
  final bool hasPhoto;

  /// "منذ يومين".
  final String ago;

  /// "رد المتجر" when the store replied.
  final String? storeReply;
}

/// The s13 overview block: average, count and a 5..1 distribution
/// (fractions 0..1).
final class StoreReviewSummary {
  const StoreReviewSummary({
    required this.productId,
    required this.average,
    required this.count,
    required this.distribution,
  });

  final String productId;
  final double average;
  final int count;

  /// Star (5..1) -> fraction of reviews.
  final Map<int, double> distribution;
}

/// The s13 tabs: الأحدث / الأعلى تقييم / بالصور (plus the مقاس chip,
/// which is a size filter, not a sort).
enum StoreReviewFilter {
  newest('newest'),
  top('top'),
  withPhotos('with_photos');

  const StoreReviewFilter(this.wire);

  final String wire;

  /// The word on the chip, in the app's own language.
  String label(StoreCatalogStrings strings) => switch (this) {
    StoreReviewFilter.newest => strings.sortNewest,
    StoreReviewFilter.top => strings.sortTopRated,
    StoreReviewFilter.withPhotos => strings.sortWithPhotos,
  };
}
