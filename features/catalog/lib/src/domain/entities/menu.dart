/// A restaurant (or store) whose menu the catalog feature shows.
final class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisines,
    required this.rating,
    required this.ratingCount,
    required this.deliveryTime,
    required this.deliveryFee,
  });

  final String id;
  final String name;
  final String cuisines;
  final double rating;
  final int ratingCount;
  final String deliveryTime;
  final double deliveryFee;

  @override
  bool operator ==(Object other) =>
      other is Restaurant &&
      other.id == id &&
      other.name == name &&
      other.cuisines == cuisines &&
      other.rating == rating &&
      other.ratingCount == ratingCount &&
      other.deliveryTime == deliveryTime &&
      other.deliveryFee == deliveryFee;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    cuisines,
    rating,
    ratingCount,
    deliveryTime,
    deliveryFee,
  );
}

/// A menu section such as "برجر".
final class MenuCategory {
  const MenuCategory({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is MenuCategory && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// A required size choice with its own price.
final class SizeOption {
  const SizeOption({
    required this.id,
    required this.label,
    required this.price,
  });

  final String id;
  final String label;
  final double price;

  @override
  bool operator ==(Object other) =>
      other is SizeOption &&
      other.id == id &&
      other.label == label &&
      other.price == price;

  @override
  int get hashCode => Object.hash(id, label, price);
}

/// An optional add-on with its surcharge.
final class ExtraOption {
  const ExtraOption({
    required this.id,
    required this.label,
    required this.price,
  });

  final String id;
  final String label;
  final double price;

  @override
  bool operator ==(Object other) =>
      other is ExtraOption &&
      other.id == id &&
      other.label == label &&
      other.price == price;

  @override
  int get hashCode => Object.hash(id, label, price);
}

/// A dish on a restaurant's menu. [price] is the base price shown in
/// lists; sizes carry their own prices when present.
final class MenuItem {
  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    this.badge,
    this.rating,
    this.ratingCount,
    this.calories,
    this.sizes = const [],
    this.extras = const [],
    this.iconKey,
    this.imageUrl,
    this.isNew = false,
  });

  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;

  /// The price before the discount. Null when the dish is not discounted,
  /// and null for every dish until the backend sends the field.
  final double? originalPrice;

  /// The owner marked the dish as newly added in the dashboard, so the home's
  /// "أضيف حديثًا" shelf shows it. False when the backend sends no flag.
  final bool isNew;

  /// The dish is on offer: it has a price before the discount that is higher
  /// than what the customer pays.
  bool get isDiscounted =>
      originalPrice != null && originalPrice! > price;

  /// Whole-percent discount like 32, or null when the dish has none.
  int? get discountPercent =>
      isDiscounted ? ((1 - price / originalPrice!) * 100).round() : null;

  final String? iconKey;
  final String? imageUrl;
  final String? badge;
  final double? rating;
  final int? ratingCount;
  final int? calories;
  final List<SizeOption> sizes;
  final List<ExtraOption> extras;

  @override
  bool operator ==(Object other) =>
      other is MenuItem && other.id == id && other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(id, categoryId);
}

/// Everything the menu screen renders in one read.
final class RestaurantMenu {
  const RestaurantMenu({
    required this.restaurant,
    required this.categories,
    required this.items,
  });

  final Restaurant restaurant;
  final List<MenuCategory> categories;
  final List<MenuItem> items;

  /// Items of one category, or the full menu when [categoryId] is null.
  List<MenuItem> itemsOf(String? categoryId) => categoryId == null
      ? items
      : items.where((item) => item.categoryId == categoryId).toList();
}
