import '../domain/entities/admin_collection.dart' show AdminPickedImage;
import 'store_admin.dart';
import 'store_admin_strings.dart';

/// In-memory store admin API: same rules as the backend (server ids,
/// CATEGORY_NOT_EMPTY, status transitions), no network. Used by tests and as
/// the offline default.
final class FakeStoreAdminRepository implements StoreAdminRepository {
  FakeStoreAdminRepository({
    List<StoreAdminCategory> categories = const [],
    List<StoreAdminProduct> products = const [],
    List<StoreAdminOrder> orders = const [],
  }) : _categories = [...categories],
       _products = [...products],
       _orders = [...orders];

  final List<StoreAdminCategory> _categories;
  final List<StoreAdminProduct> _products;
  final List<StoreAdminOrder> _orders;
  int _seq = 0;

  /// Filenames uploaded through [uploadImage] (tests read it).
  final List<String> uploaded = [];

  /// The words the owner reads, in the app's own language.
  StoreAdminStrings get _s => StoreAdminStrings.forAppLanguage;

  @override
  Future<String> uploadImage(String appId, AdminPickedImage image) async {
    _maybeFail();
    if (image.bytes.isEmpty) {
      throw StoreAdminException('INVALID_IMAGE', _s.imageEmpty);
    }
    uploaded.add(image.filename);
    return 'https://media.example/$appId/${++_seq}-${image.filename}';
  }

  /// When set, every call throws it once (tests of error states).
  StoreAdminException? failNext;

  void _maybeFail() {
    final e = failNext;
    if (e != null) {
      failNext = null;
      throw e;
    }
  }

  int _count(String categoryId) =>
      _products.where((p) => p.categoryId == categoryId).length;

  StoreAdminCategory _withCount(StoreAdminCategory c) => StoreAdminCategory(
    id: c.id,
    name: c.name,
    subtitle: c.subtitle,
    productCount: _count(c.id),
    position: c.position,
    iconKey: c.iconKey,
    imageUrl: c.imageUrl,
  );

  StoreAdminCategory _cat(String id, StoreAdminCategoryInput i) =>
      StoreAdminCategory(
        id: id,
        name: i.name.trim(),
        subtitle: i.subtitle,
        position: i.position,
        iconKey: i.iconKey,
        imageUrl: i.imageUrl,
      );

  StoreAdminProduct _prod(
    String id,
    StoreAdminProductInput i, [
    StoreAdminProduct? old,
  ]) => StoreAdminProduct(
    id: id,
    categoryId: i.categoryId,
    name: i.name.trim(),
    brand: i.brand,
    description: i.description,
    price: i.price,
    oldPrice: i.oldPrice,
    isNew: i.isNew,
    sizes: i.sizes,
    colors: i.colors,
    imageUrl: i.imageUrl,
    rating: old?.rating ?? 0,
    ratingCount: old?.ratingCount ?? 0,
    soldCount: old?.soldCount ?? 0,
  );

  @override
  Future<List<StoreAdminCategory>> categories(String appId) async {
    _maybeFail();
    return [for (final c in _categories) _withCount(c)];
  }

  @override
  Future<StoreAdminCategory> createCategory(
    String appId,
    StoreAdminCategoryInput input,
  ) async {
    _maybeFail();
    final msg = validateCategory(input);
    if (msg != null) throw StoreAdminException('INVALID_NAME', msg);
    final c = _cat('scat-${++_seq}', input);
    _categories.add(c);
    return c;
  }

  @override
  Future<StoreAdminCategory> updateCategory(
    String appId,
    String id,
    StoreAdminCategoryInput input,
  ) async {
    _maybeFail();
    final i = _categories.indexWhere((c) => c.id == id);
    if (i < 0)
      throw StoreAdminException('CATEGORY_NOT_FOUND', _s.sectionNotFound);
    final msg = validateCategory(input);
    if (msg != null) throw StoreAdminException('INVALID_NAME', msg);
    return _categories[i] = _cat(id, input);
  }

  @override
  Future<void> deleteCategory(String appId, String id) async {
    _maybeFail();
    if (!_categories.any((c) => c.id == id)) {
      throw StoreAdminException('CATEGORY_NOT_FOUND', _s.sectionNotFound);
    }
    if (_count(id) > 0) {
      throw StoreAdminException('CATEGORY_NOT_EMPTY', _s.sectionNotEmpty);
    }
    _categories.removeWhere((c) => c.id == id);
  }

  @override
  Future<List<StoreAdminProduct>> products(String appId) async {
    _maybeFail();
    return List.unmodifiable(_products);
  }

  @override
  Future<StoreAdminProduct> createProduct(
    String appId,
    StoreAdminProductInput input,
  ) async {
    _maybeFail();
    final msg = validateProduct(input);
    if (msg != null) throw StoreAdminException('INVALID_PRICE', msg);
    if (!_categories.any((c) => c.id == input.categoryId)) {
      throw StoreAdminException('CATEGORY_NOT_FOUND', _s.sectionNotFound);
    }
    final p = _prod('sp-${++_seq}', input);
    _products.add(p);
    return p;
  }

  @override
  Future<StoreAdminProduct> updateProduct(
    String appId,
    String id,
    StoreAdminProductInput input,
  ) async {
    _maybeFail();
    final i = _products.indexWhere((p) => p.id == id);
    if (i < 0)
      throw StoreAdminException('PRODUCT_NOT_FOUND', _s.productNotFound);
    final msg = validateProduct(input);
    if (msg != null) throw StoreAdminException('INVALID_PRICE', msg);
    return _products[i] = _prod(id, input, _products[i]);
  }

  @override
  Future<void> deleteProduct(String appId, String id) async {
    _maybeFail();
    if (!_products.any((p) => p.id == id)) {
      throw StoreAdminException('PRODUCT_NOT_FOUND', _s.productNotFound);
    }
    _products.removeWhere((p) => p.id == id);
  }

  @override
  Future<List<StoreAdminOrder>> orders(String appId) async {
    _maybeFail();
    return List.unmodifiable(_orders);
  }

  @override
  Future<StoreAdminOrder> setOrderStatus(
    String appId,
    String orderId,
    StoreOrderStatus status,
  ) async {
    _maybeFail();
    final i = _orders.indexWhere((o) => o.orderId == orderId);
    if (i < 0) throw StoreAdminException('ORDER_NOT_FOUND', _s.orderNotFound);
    final o = _orders[i];
    if (!o.status.next.contains(status)) {
      throw StoreAdminException('INVALID_TRANSITION', _s.invalidTransition);
    }
    return _orders[i] = StoreAdminOrder(
      orderId: o.orderId,
      number: o.number,
      status: status,
      userId: o.userId,
      placedOn: o.placedOn,
      etaLabel: o.etaLabel,
      itemCount: o.itemCount,
      total: o.total,
      couponCode: o.couponCode,
    );
  }
}
