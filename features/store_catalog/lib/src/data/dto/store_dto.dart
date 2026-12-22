import '../../domain/entities/store_product.dart';
import '../../domain/entities/store_review.dart';

/// Wire DTO for the backend `StoreProductDto`: camelCase keys.
final class StoreProductDto {
  const StoreProductDto({required this.product});

  final StoreProduct product;

  factory StoreProductDto.fromJson(Map<String, dynamic> json) {
    return StoreProductDto(
      product: StoreProduct(
        id: json['id'] as String,
        categoryId: json['categoryId'] as String,
        iconKey: json['iconKey'] as String?,
        imageUrl: json['imageUrl'] as String?,
        name: json['name'] as String,
        brand: json['brand'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        oldPrice: (json['oldPrice'] as num?)?.toDouble(),
        discountPercent: (json['discountPercent'] as num?)?.toInt(),
        // A product nobody has reviewed yet comes back with no rating at all
        // once the server stops seeding it: 0, not a crash on the whole page.
        rating: (json['rating'] as num? ?? 0).toDouble(),
        ratingCount: (json['ratingCount'] as num? ?? 0).toInt(),
        soldCount: (json['soldCount'] as num? ?? 0).toInt(),
        isNew: json['isNew'] as bool? ?? false,
        sizes: (json['sizes'] as List<dynamic>? ?? const [])
            .map((e) => e as String)
            .toList(growable: false),
        colors: (json['colors'] as List<dynamic>? ?? const [])
            .map((e) => e as String)
            .toList(growable: false),
      ),
    );
  }
}

/// The home response wrapper (design s1 bundle).
final class StoreHomeDto {
  const StoreHomeDto({required this.home});

  final StoreHome home;

  factory StoreHomeDto.fromJson(Map<String, dynamic> json) {
    List<StoreProduct> productsOf(String key) =>
        (json[key] as List<dynamic>? ?? const [])
            .map(
              (e) =>
                  StoreProductDto.fromJson(e as Map<String, dynamic>).product,
            )
            .toList(growable: false);
    return StoreHomeDto(
      home: StoreHome(
        storeName: json['storeName'] as String,
        categories: (json['categories'] as List<dynamic>? ?? const [])
            .map((e) => e as Map<String, dynamic>)
            .map(
              (c) => StoreCategory(
                id: c['id'] as String,
                name: c['name'] as String,
                subtitle: c['subtitle'] as String? ?? '',
                productCount: (c['productCount'] as num? ?? 0).toInt(),
                iconKey: c['iconKey'] as String?,
                imageUrl: c['imageUrl'] as String?,
              ),
            )
            .toList(growable: false),
        flashProducts: productsOf('flashProducts'),
        // An absent end reads as ended, not as a countdown the store invented.
        flashEndsAt:
            DateTime.tryParse(json['flashEndsAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        newProducts: productsOf('newProducts'),
        featuredProducts: productsOf('featuredProducts'),
        banner: _bannerOf(json['banner']),
      ),
    );
  }
}

/// The listing response wrapper: `{"products": [...]}`.
final class StoreProductListDto {
  const StoreProductListDto({required this.products});

  final List<StoreProduct> products;

  factory StoreProductListDto.fromJson(Map<String, dynamic> json) {
    return StoreProductListDto(
      products: (json['products'] as List<dynamic>? ?? const [])
          .map(
            (e) => StoreProductDto.fromJson(e as Map<String, dynamic>).product,
          )
          .toList(growable: false),
    );
  }
}

/// `/api/v1/store/products/{id}/reviews` payload.
final class StoreReviewsDto {
  const StoreReviewsDto({required this.reviews});

  final List<StoreReview> reviews;

  /// One review, the shape the POST answers with: `{"review": {...}}`.
  static StoreReview reviewFromJson(Map<String, dynamic> m) => StoreReview(
    id: m['id'] as String? ?? '',
    author: m['author'] as String? ?? '',
    sizeLabel: m['sizeLabel'] as String? ?? '',
    stars: (m['stars'] as num? ?? 0).toInt(),
    text: m['text'] as String? ?? '',
    helpfulCount: (m['helpfulCount'] as num? ?? 0).toInt(),
    hasPhoto: m['hasPhoto'] as bool? ?? false,
    ago: m['ago'] as String? ?? '',
    storeReply: m['storeReply'] as String?,
  );

  factory StoreReviewsDto.fromJson(Map<String, dynamic> json) =>
      StoreReviewsDto(
        reviews: (json['reviews'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return StoreReview(
                id: m['id'] as String? ?? '',
                author: m['author'] as String? ?? '',
                sizeLabel: m['sizeLabel'] as String? ?? '',
                stars: (m['stars'] as num? ?? 0).toInt(),
                text: m['text'] as String? ?? '',
                helpfulCount: (m['helpfulCount'] as num? ?? 0).toInt(),
                hasPhoto: m['hasPhoto'] as bool? ?? false,
                ago: m['ago'] as String? ?? '',
                storeReply: m['storeReply'] as String?,
              );
            })
            .toList(growable: false),
      );
}

/// `/api/v1/store/products/{id}/reviews/summary` payload.
final class StoreReviewSummaryDto {
  const StoreReviewSummaryDto({required this.summary});

  final StoreReviewSummary summary;

  factory StoreReviewSummaryDto.fromJson(Map<String, dynamic> json) {
    final raw = json['distribution'] as Map<String, dynamic>? ?? const {};
    return StoreReviewSummaryDto(
      summary: StoreReviewSummary(
        productId: json['productId'] as String? ?? '',
        average: (json['average'] as num? ?? 0).toDouble(),
        count: (json['count'] as num? ?? 0).toInt(),
        distribution: {
          for (final e in raw.entries)
            int.tryParse(e.key) ?? 0: (e.value as num).toDouble(),
        },
      ),
    );
  }
}

StoreBanner? _bannerOf(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final url = raw['imageUrl'];
  if (url is! String || url.isEmpty) return null;
  return StoreBanner(
    imageUrl: url,
    title: raw['title'] as String? ?? '',
    subtitle: raw['subtitle'] as String? ?? '',
    ctaLabel: raw['ctaLabel'] as String? ?? '',
  );
}
