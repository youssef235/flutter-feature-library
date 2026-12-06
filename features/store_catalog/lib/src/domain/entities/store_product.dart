/// One store department (design s1 chips / s2 rows).
final class StoreCategory {
  const StoreCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.productCount,
    this.iconKey,
    this.imageUrl,
  });

  final String id;

  /// Dashboard-managed icon key and image; null shows a neutral placeholder.
  final String? iconKey;
  final String? imageUrl;

  /// e.g. أحذية.
  final String name;

  /// e.g. سنيكرز، رياضي، كلاسيك.
  final String subtitle;

  /// e.g. ١٢٤ منتج.
  final int productCount;

  @override
  bool operator ==(Object other) =>
      other is StoreCategory &&
      other.id == id &&
      other.name == name &&
      other.subtitle == subtitle &&
      other.productCount == productCount;

  @override
  int get hashCode => Object.hash(id, name, subtitle, productCount);
}

/// One store product (design s3 listing / s4 detail). Prices in pounds.
final class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    this.oldPrice,
    this.discountPercent,
    required this.rating,
    required this.ratingCount,
    required this.soldCount,
    this.isNew = false,
    this.sizes = const [],
    this.colors = const [],
    this.iconKey,
    this.imageUrl,
  });

  final String id;
  final String categoryId;

  /// Dashboard-managed icon key and image; null shows a neutral placeholder.
  final String? iconKey;
  final String? imageUrl;

  /// e.g. سنيكرز إير رانر.
  final String name;

  /// e.g. نايك سبورت.
  final String brand;
  final String description;
  final double price;

  /// Strikethrough price, e.g. ٢٬٢٠٠ ج.
  final double? oldPrice;

  /// Badge like -٣٢٪; null without a discount.
  final int? discountPercent;
  final double rating;
  final int ratingCount;

  /// e.g. بيع ٣٢٠+ مرة.
  final int soldCount;
  final bool isNew;

  /// e.g. EU sizes ٤٠..٤٥, already Arabic-Indic from the server.
  final List<String> sizes;
  final List<String> colors;

  @override
  bool operator ==(Object other) =>
      other is StoreProduct &&
      other.id == id &&
      other.name == name &&
      other.price == price &&
      other.oldPrice == oldPrice;

  @override
  int get hashCode => Object.hash(id, name, price, oldPrice);
}

/// The store home bundle (design s1): categories, flash sale, new arrivals.
final class StoreHome {
  const StoreHome({
    required this.storeName,
    required this.categories,
    required this.flashProducts,
    required this.flashEndsAt,
    required this.newProducts,
    this.featuredProducts = const [],
    this.banner,
  });

  /// e.g. ستايل هب.
  final String storeName;
  final List<StoreCategory> categories;
  final List<StoreProduct> flashProducts;
  final DateTime flashEndsAt;
  final List<StoreProduct> newProducts;

  /// The store's featured picks, up to eight, in the same shape as
  /// [flashProducts]. The backend fills it for every app; the home uses it
  /// when there is neither a flash offer nor a new item to show.
  final List<StoreProduct> featuredProducts;

  /// Dashboard-managed home banner; null keeps the built-in one.
  final StoreBanner? banner;
}

/// The home banner the store owner uploads in the dashboard.
final class StoreBanner {
  const StoreBanner({
    required this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.ctaLabel = '',
  });

  final String imageUrl;
  final String title;
  final String subtitle;
  final String ctaLabel;
}
