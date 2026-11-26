import '../../domain/entities/store_product.dart';

/// Wire DTO for the backend `StoreProductDto`: camelCase keys.
final class StoreProductDto {
  const StoreProductDto({required this.product});

  final StoreProduct product;

  factory StoreProductDto.fromJson(Map<String, dynamic> json) {
    return StoreProductDto(
      product: StoreProduct(
        id: json['id'] as String,
        categoryId: json['categoryId'] as String,
        name: json['name'] as String,
        brand: json['brand'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        oldPrice: (json['oldPrice'] as num?)?.toDouble(),
        discountPercent: (json['discountPercent'] as num?)?.toInt(),
        rating: (json['rating'] as num).toDouble(),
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
            .map((e) =>
                StoreProductDto.fromJson(e as Map<String, dynamic>).product)
            .toList(growable: false);
    return StoreHomeDto(
      home: StoreHome(
        storeName: json['storeName'] as String,
        categories: (json['categories'] as List<dynamic>? ?? const [])
            .map((e) => e as Map<String, dynamic>)
            .map((c) => StoreCategory(
                  id: c['id'] as String,
                  name: c['name'] as String,
                  subtitle: c['subtitle'] as String? ?? '',
                  productCount: (c['productCount'] as num? ?? 0).toInt(),
                ))
            .toList(growable: false),
        flashProducts: productsOf('flashProducts'),
        flashEndsAt: DateTime.parse(json['flashEndsAt'] as String),
        newProducts: productsOf('newProducts'),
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
          .map((e) =>
              StoreProductDto.fromJson(e as Map<String, dynamic>).product)
          .toList(growable: false),
    );
  }
}
