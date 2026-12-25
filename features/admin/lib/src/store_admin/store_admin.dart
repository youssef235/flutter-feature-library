/// Owner-side management of a store app: categories, products and orders
/// over `/api/v1/store-admin/{appId}/...` (D17). Pure domain, no Flutter.
library;

import '../domain/entities/admin_collection.dart' show AdminPickedImage;
import 'store_admin_strings.dart';

/// The first page number of the store-admin list endpoints (BE-6 evidence:
/// 0-based). The one place to change if the backend ever changes it.
const storeAdminPageBase = 0;

/// Page size sent to the list endpoints (backend default 20, maximum 100).
const storeAdminPageSize = 20;

final class StoreAdminCategory {
  const StoreAdminCategory({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.productCount = 0,
    this.position,
    this.iconKey,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String subtitle;
  final int productCount;
  final int? position;
  final String? iconKey;
  final String? imageUrl;
}

/// What the owner may send for a category (id is server generated).
final class StoreAdminCategoryInput {
  const StoreAdminCategoryInput({
    required this.name,
    this.subtitle = '',
    this.position,
    this.iconKey,
    this.imageUrl,
  });

  final String name;
  final String subtitle;
  final int? position;
  final String? iconKey;
  final String? imageUrl;
}

final class StoreAdminProduct {
  const StoreAdminProduct({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    this.brand = '',
    this.description = '',
    this.oldPrice,
    this.isNew = false,
    this.sizes = const [],
    this.colors = const [],
    this.imageUrl,
    this.rating = 0,
    this.ratingCount = 0,
    this.soldCount = 0,
  });

  final String id;
  final String categoryId;
  final String name;
  final String brand;
  final String description;
  final double price;
  final double? oldPrice;
  final bool isNew;
  final List<String> sizes;
  final List<String> colors;
  final String? imageUrl;

  /// Read-only for the owner: set by customers.
  final double rating;
  final int ratingCount;
  final int soldCount;
}

final class StoreAdminProductInput {
  const StoreAdminProductInput({
    required this.categoryId,
    required this.name,
    required this.price,
    this.brand = '',
    this.description = '',
    this.oldPrice,
    this.isNew = false,
    this.sizes = const [],
    this.colors = const [],
    this.imageUrl,
  });

  final String categoryId;
  final String name;
  final double price;
  final String brand;
  final String description;
  final double? oldPrice;
  final bool isNew;
  final List<String> sizes;
  final List<String> colors;
  final String? imageUrl;
}

enum StoreOrderStatus {
  preparing('PREPARING'),
  onTheWay('ON_THE_WAY'),
  delivered('DELIVERED'),
  canceled('CANCELED');

  const StoreOrderStatus(this.wire);

  final String wire;

  /// The status as the owner reads it, in the app's own language.
  String get label => switch (this) {
    preparing => StoreAdminStrings.forAppLanguage.statusPreparing,
    onTheWay => StoreAdminStrings.forAppLanguage.statusOnTheWay,
    delivered => StoreAdminStrings.forAppLanguage.statusDelivered,
    canceled => StoreAdminStrings.forAppLanguage.statusCanceled,
  };

  /// Allowed next statuses (backend: anything else is 409 INVALID_TRANSITION).
  List<StoreOrderStatus> get next => switch (this) {
    preparing => const [onTheWay, canceled],
    onTheWay => const [delivered, canceled],
    delivered || canceled => const [],
  };

  static StoreOrderStatus? parse(String? wire) {
    for (final s in values) {
      if (s.wire == wire) return s;
    }
    return null;
  }
}

final class StoreAdminOrder {
  const StoreAdminOrder({
    required this.orderId,
    required this.number,
    required this.status,
    this.userId = '',
    this.placedOn = '',
    this.etaLabel = '',
    this.itemCount = 0,
    this.total = 0,
    this.couponCode,
  });

  final String orderId;
  final String number;
  final StoreOrderStatus status;
  final String userId;
  final String placedOn;
  final String etaLabel;
  final int itemCount;
  final double total;
  final String? couponCode;
}

/// Sales total for the dashboard: canceled orders never count toward it.
double activeRevenue(Iterable<StoreAdminOrder> orders) => orders
    .where((o) => o.status != StoreOrderStatus.canceled)
    .fold<double>(0, (a, o) => a + o.total);

/// Domain failure; [message] is user-presentable Arabic.
final class StoreAdminException implements Exception {
  const StoreAdminException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreAdminException($code): $message';
}

abstract interface class StoreAdminRepository {
  Future<List<StoreAdminCategory>> categories(String appId);
  Future<StoreAdminCategory> createCategory(
    String appId,
    StoreAdminCategoryInput input,
  );
  Future<StoreAdminCategory> updateCategory(
    String appId,
    String id,
    StoreAdminCategoryInput input,
  );
  Future<void> deleteCategory(String appId, String id);

  Future<List<StoreAdminProduct>> products(String appId);
  Future<StoreAdminProduct> createProduct(
    String appId,
    StoreAdminProductInput input,
  );
  Future<StoreAdminProduct> updateProduct(
    String appId,
    String id,
    StoreAdminProductInput input,
  );
  Future<void> deleteProduct(String appId, String id);

  /// Uploads a picked image to `store-admin/{appId}/media` and returns its
  /// public http(s) URL.
  Future<String> uploadImage(String appId, AdminPickedImage image);

  Future<List<StoreAdminOrder>> orders(String appId);
  Future<StoreAdminOrder> setOrderStatus(
    String appId,
    String orderId,
    StoreOrderStatus status,
  );
}

/// Client-side checks that mirror the backend's INVALID_* codes, so the owner
/// sees the problem before a round trip.
String? validateCategory(StoreAdminCategoryInput i) {
  final s = StoreAdminStrings.forAppLanguage;
  if (i.name.trim().isEmpty) return s.validateSectionName;
  return _checkUrl(i.imageUrl);
}

String? validateProduct(StoreAdminProductInput i) {
  final s = StoreAdminStrings.forAppLanguage;
  if (i.name.trim().isEmpty) return s.validateProductName;
  if (i.categoryId.isEmpty) return s.validateSection;
  if (!(i.price > 0)) return s.validatePrice;
  final old = i.oldPrice;
  if (old != null && old <= 0) return s.validateOldPrice;
  // The old price is the crossed-out one: below the current price it is not a
  // discount, it is a mistake, so the form refuses it before the round trip.
  if (old != null && old <= i.price) return s.validateOldPriceBelow;
  return _checkUrl(i.imageUrl);
}

String? _checkUrl(String? url) {
  if (url == null || url.trim().isEmpty) return null;
  final u = Uri.tryParse(url.trim());
  final ok =
      u != null &&
      (u.scheme == 'http' || u.scheme == 'https') &&
      u.host.isNotEmpty;
  return ok ? null : StoreAdminStrings.forAppLanguage.validateUrl;
}
