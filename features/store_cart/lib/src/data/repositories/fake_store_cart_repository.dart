import 'dart:convert';

import '../../domain/entities/store_cart.dart';
import '../../domain/repositories/store_cart_repository.dart';

/// A price for a product this fake does not carry: the app's own catalog, in
/// the shape the cart prices a line from (name, price, and the old price the
/// season discount is computed from).
typedef FakeProductLookup =
    ({String name, double price, double? old})? Function(String productId);

/// Offline store cart seeded with the design s6's exact lines. Mirrors the
/// backend's pricing: season discount from old prices, free shipping over
/// the threshold, prices resolved from the catalog, never the client.
///
/// The catalog it prices from is the store demo's eight products. A template
/// preview shows another app's catalog (a pharmacy's sunscreen, a clinic's
/// service), so the host can pass [FakeProductLookup] and a line it does not
/// know is priced from that app's own catalog instead of being refused.
final class FakeStoreCartRepository implements StoreCartRepository {
  FakeStoreCartRepository({
    double freeShippingThreshold = 5000,
    bool seeded = true,
    List<StoreShippingCity>? cities,
    this.productLookup,
    this.readCartJson,
    this.writeCartJson,
  }) : _threshold = freeShippingThreshold,
       _seeded = seeded,
       _cities = cities ?? _seedCities;

  static const List<StoreShippingCity> _seedCities = [
    StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
    StoreShippingCity(id: 'cty-cairo', name: 'القاهرة', price: 40),
  ];

  final List<StoreShippingCity> _cities;

  /// Prices the products this fake's own demo catalog does not hold. The host
  /// sets it once it has the app's catalog in hand.
  FakeProductLookup? productLookup;

  /// A preview's cart must survive a refresh. The host hands these two in: the
  /// lines are read back when the fake is built and written after every
  /// change. Null (tests, a plain in-memory cart) keeps it purely in memory.
  String? Function()? readCartJson;
  void Function(String json)? writeCartJson;

  final List<StoreAddress> _addresses = [];

  /// Set when the test wants the server to refuse a typed address, as a store
  /// app's does while the saved-addresses feature is closed to it.
  bool failAddressSave = false;
  var _nextAddress = 1;

  @override
  Future<List<StoreAddress>> addresses(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return List.unmodifiable(_addresses);
  }

  @override
  Future<StoreAddress> saveAddress(
    String userId, {
    required String details,
    required String phone,
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (failAddressSave) {
      throw const StoreCartException(
        'FEATURE_NOT_ENABLED',
        'هذه الخاصية غير مفعّلة في هذا التطبيق.',
      );
    }
    final city = _cities.where((c) => c.id == cityId).firstOrNull;
    final address = StoreAddress(
      id: 'adr-${_nextAddress++}',
      label: 'المنزل',
      details: details,
      phone: phone,
      cityId: city?.id ?? '',
      cityName: city?.name ?? '',
    );
    _addresses.add(address);
    return address;
  }

  @override
  Future<List<StoreShippingCity>> cities() async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return List.unmodifiable(_cities);
  }

  final double _threshold;

  /// A preview starts with an empty cart: a badge that already reads 4 on a
  /// fresh screen looks like a bug, not a demo.
  final bool _seeded;

  late final List<StoreCartEntry> _entries = _restore();

  /// The lines the host saved last time, or the demo seed on a first visit.
  /// A saved empty list is a cart the customer emptied, not a fresh one.
  List<StoreCartEntry> _restore() {
    final saved = readCartJson?.call();
    if (saved == null || saved.isEmpty) {
      return _seeded ? [..._seed] : <StoreCartEntry>[];
    }
    try {
      final decoded = jsonDecode(saved);
      if (decoded is! List) return _seeded ? [..._seed] : <StoreCartEntry>[];
      final restored = <StoreCartEntry>[];
      for (final row in decoded) {
        if (row is! Map) continue;
        restored.add(
          StoreCartEntry(
            id: '${row['id']}',
            productId: '${row['productId']}',
            name: '${row['name']}',
            sizeLabel: '${row['sizeLabel'] ?? ''}',
            colorLabel: '${row['colorLabel'] ?? ''}',
            unitPrice: (row['unitPrice'] as num).toDouble(),
            oldUnitPrice: (row['oldUnitPrice'] as num?)?.toDouble(),
            quantity: (row['quantity'] as num).toInt(),
            iconKey: row['iconKey'] as String?,
            imageUrl: row['imageUrl'] as String?,
          ),
        );
      }
      // A new line must not collide with a restored one.
      for (final e in restored) {
        final n = int.tryParse(e.id.replaceFirst('sce-', ''));
        if (n != null && n >= _nextId) _nextId = n + 1;
      }
      return restored;
    } catch (_) {
      // Unreadable saved state is not worth a broken cart: start clean.
      return _seeded ? [..._seed] : <StoreCartEntry>[];
    }
  }

  /// Writes the lines the host keeps, after every change that touches them.
  void _save() {
    final write = writeCartJson;
    if (write == null) return;
    write(
      jsonEncode([
        for (final e in _entries)
          {
            'id': e.id,
            'productId': e.productId,
            'name': e.name,
            'sizeLabel': e.sizeLabel,
            'colorLabel': e.colorLabel,
            'unitPrice': e.unitPrice,
            'oldUnitPrice': e.oldUnitPrice,
            'quantity': e.quantity,
            'iconKey': e.iconKey,
            'imageUrl': e.imageUrl,
          },
      ]),
    );
  }

  static const List<StoreCartEntry> _seed = [
    const StoreCartEntry(
      id: 'sce-1',
      productId: 'sp-air-runner',
      name: 'سنيكرز إير رانر',
      sizeLabel: '٤٢',
      colorLabel: 'بنفسجي ليلي',
      unitPrice: 1499,
      oldUnitPrice: 2200,
      quantity: 1,
    ),
    const StoreCartEntry(
      id: 'sce-2',
      productId: 'sp-oversize-tee',
      name: 'تيشيرت أوفرسايز',
      sizeLabel: 'L',
      colorLabel: 'أسود',
      unitPrice: 350,
      oldUnitPrice: 500,
      quantity: 2,
    ),
    const StoreCartEntry(
      id: 'sce-3',
      productId: 'sp-luna-watch',
      name: 'ساعة لونا كلاسيك',
      sizeLabel: '',
      colorLabel: 'فضي — حزام جلد',
      unitPrice: 2899,
      quantity: 1,
    ),
  ];
  var _nextId = 4;
  var _orders = 1000;

  /// The one code this fake honours, mirroring the store's own 10% coupon.
  static const _knownCode = 'STORE10';
  String _couponCode = '';

  /// Sample catalog prices so add() resolves server-side like the backend.
  static const Map<String, ({String name, double price, double? old})>
  _catalog = {
    'sp-air-runner': (name: 'سنيكرز إير رانر', price: 1499, old: 2200.0),
    'sp-cloud-walk': (name: 'سنيكرز كلود ووك', price: 1899, old: null),
    'sp-night-vapor': (name: 'سنيكرز نايت فيبر', price: 2499, old: null),
    'sp-trail-pro': (name: 'سنيكرز تريل برو', price: 2999, old: null),
    'sp-flex-runner': (name: 'حذاء رياضي فليكس', price: 999, old: null),
    'sp-oversize-tee': (name: 'تيشيرت أوفرسايز', price: 350, old: 500.0),
    'sp-luna-watch': (name: 'ساعة لونا كلاسيك', price: 2899, old: null),
    'sp-pro-light-buds': (name: 'سماعة برو لايت', price: 1999, old: null),
  };

  StoreCartView _view(ShippingMethod method, {String? cityId}) {
    final city = cityId == null
        ? null
        : _cities.where((c) => c.id == cityId).firstOrNull;
    final subtotal = _entries.fold(0.0, (s, e) => s + e.lineTotal);
    final discount = _entries.fold(0.0, (s, e) {
      final old = e.oldUnitPrice;
      return old == null || old <= e.unitPrice
          ? s
          : s + (old - e.unitPrice) * e.quantity;
    });
    final discounted = subtotal - discount;
    final couponDiscount = _couponCode.isEmpty
        ? 0.0
        : double.parse((discounted * 0.1).toStringAsFixed(2));
    final remaining = _threshold <= 0
        ? 0.0
        : (discounted >= _threshold ? 0.0 : _threshold - discounted);
    final needsCity = method == ShippingMethod.delivery && city == null;
    final shippingCost = remaining == 0 || method == ShippingMethod.pickup
        ? 0.0
        : (city?.price ?? 0.0);
    return StoreCartView(
      entries: List.unmodifiable(_entries),
      subtotal: subtotal,
      seasonDiscount: discount,
      shippingMethod: method,
      shippingCost: shippingCost,
      total: discounted - couponDiscount + shippingCost,
      freeShippingThreshold: _threshold,
      remainingForFreeShipping: remaining,
      shippingCity: city,
      needsCity: needsCity,
      shippingLabel: method.label,
      couponCode: _couponCode,
      couponDiscount: couponDiscount,
    );
  }

  @override
  Future<StoreCartView> view(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCartView> add(
    String userId, {
    required String productId,
    required int quantity,
    String? sizeLabel,
    String? colorLabel,
    required ShippingMethod shipping,
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final product = _catalog[productId] ?? productLookup?.call(productId);
    if (product == null) {
      throw const StoreCartException('product_not_found', 'هذا المنتج غير موجود');
    }
    _entries.add(
      StoreCartEntry(
        id: 'sce-${_nextId++}',
        productId: productId,
        name: product.name,
        sizeLabel: sizeLabel ?? '',
        colorLabel: colorLabel ?? '',
        unitPrice: product.price,
        oldUnitPrice: product.old,
        quantity: quantity,
      ),
    );
    _save();
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCartView> changeQuantity(
    String userId,
    String entryId,
    int quantity,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final index = _entries.indexWhere((e) => e.id == entryId);
    if (index < 0) {
      throw const StoreCartException(
        'entry_not_found',
        'هذا السطر غير موجود في السلة',
      );
    }
    if (quantity <= 0) {
      _entries.removeAt(index);
    } else {
      _entries[index] = _entries[index].copyWith(quantity: quantity);
    }
    _save();
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCartView> remove(
    String userId,
    String entryId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _entries.removeWhere((e) => e.id == entryId);
    _save();
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCartView> applyCoupon(
    String userId,
    String code,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (code.trim().toUpperCase() != _knownCode) {
      throw const StoreCartException('coupon_not_found', 'هذا الكود غير موجود');
    }
    _couponCode = code.trim().toUpperCase();
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCartView> removeCoupon(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _couponCode = '';
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCartView> clear(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _entries.clear();
    _save();
    return _view(shipping, cityId: cityId);
  }

  @override
  Future<StoreCheckoutResult> checkout(
    String userId, {
    required String addressLabel,
    required ShippingMethod shipping,
    String? paymentLabel,
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (addressLabel.trim().isEmpty) {
      throw const StoreCartException(
        'address_required',
        'لازم تختار عنوان الشحن',
      );
    }
    if (_entries.isEmpty) {
      throw const StoreCartException('cart_empty', 'السلة فاضية');
    }
    final cart = _view(shipping, cityId: cityId);
    if (cart.needsCity) {
      throw const StoreCartException(
        'CITY_REQUIRED',
        'اختار مدينة التوصيل الأول.',
      );
    }
    final result = StoreCheckoutResult(
      orderNumber: 'SO-${++_orders}',
      itemCount: cart.itemCount,
      total: cart.total,
      shippingMethod: shipping,
      addressLabel: addressLabel,
      paymentLabel: paymentLabel ?? 'الدفع عند الاستلام',
      shippingCityName: cart.shippingCity?.name ?? '',
      shippingLabel: shipping.label,
      etaLabel: shipping.eta,
    );
    _entries.clear();
    return result;
  }
}
