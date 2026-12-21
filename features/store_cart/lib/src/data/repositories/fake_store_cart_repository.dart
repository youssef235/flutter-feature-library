import 'dart:convert';

import 'package:app_core/app_core.dart';

import '../../domain/entities/store_cart.dart';
import '../../domain/repositories/store_cart_repository.dart';

/// Offline store cart seeded with the design s6's exact lines. Mirrors the
/// backend's pricing: season discount from old prices, free shipping over
/// the threshold, prices resolved from the catalog, never the client.
final class FakeStoreCartRepository implements StoreCartRepository {
  FakeStoreCartRepository({
    double freeShippingThreshold = 5000,
    bool seeded = true,
    List<StoreShippingCity>? cities,
    this.storage,
    this.lookup,
    this.storageKey = 'store_cart.lines.v1',
  }) : _threshold = freeShippingThreshold,
       _seeded = seeded,
       _cities = cities ?? _seedCities;

  /// Where a preview keeps the cart between reloads: the host's own store,
  /// the way the deposit and the reminders keep theirs. Null keeps the cart
  /// in memory, which is what the tests use.
  final KeyValueStore? storage;
  final String storageKey;

  /// A product the sample catalog below does not know, resolved from the
  /// app's real catalog: a previewed pharmacy's products are not the design's
  /// sneakers, and the price still comes from the catalog, never the screen.
  final ({String name, double price, double? old})? Function(String productId)?
  lookup;

  var _hydrated = false;

  void _hydrate() {
    if (_hydrated) return;
    _hydrated = true;
    final raw = storage?.read(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _entries
        ..clear()
        ..addAll(
          list.map(
            (m) => StoreCartEntry(
              id: m['id'] as String,
              productId: m['productId'] as String,
              name: m['name'] as String,
              sizeLabel: (m['size'] as String?) ?? '',
              colorLabel: (m['color'] as String?) ?? '',
              unitPrice: (m['price'] as num).toDouble(),
              oldUnitPrice: (m['old'] as num?)?.toDouble(),
              quantity: (m['qty'] as num).toInt(),
            ),
          ),
        );
      var maxId = 3;
      for (final m in list) {
        final id = m['id'] as String;
        if (!id.startsWith('sce-')) continue;
        final n = int.tryParse(id.substring(4)) ?? 0;
        if (n > maxId) maxId = n;
      }
      _nextId = maxId + 1;
    } catch (_) {
      // A store that no longer parses starts empty rather than crashing.
    }
  }

  Future<void> _persist() async {
    final store = storage;
    if (store == null) return;
    await store.write(
      storageKey,
      jsonEncode([
        for (final e in _entries)
          {
            'id': e.id,
            'productId': e.productId,
            'name': e.name,
            'size': e.sizeLabel,
            'color': e.colorLabel,
            'price': e.unitPrice,
            'old': e.oldUnitPrice,
            'qty': e.quantity,
          },
      ]),
    );
  }

  static const List<StoreShippingCity> _seedCities = [
    StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
    StoreShippingCity(id: 'cty-cairo', name: 'القاهرة', price: 40),
  ];

  final List<StoreShippingCity> _cities;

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
    String? cityId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (failAddressSave) {
      throw const StoreCartException(
        'FEATURE_NOT_ENABLED',
        'الخاصية دي مش مفعّلة في التطبيق ده.',
      );
    }
    final city = _cities.where((c) => c.id == cityId).firstOrNull;
    final address = StoreAddress(
      id: 'adr-${_nextAddress++}',
      label: 'المنزل',
      details: details,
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

  late final List<StoreCartEntry> _entries =
      _seeded ? [..._seed] : <StoreCartEntry>[];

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
    _hydrate();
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
    _hydrate();
    final product = _catalog[productId] ?? lookup?.call(productId);
    if (product == null) {
      throw const StoreCartException('product_not_found', 'المنتج ده مش موجود');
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
    await _persist();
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
    _hydrate();
    final index = _entries.indexWhere((e) => e.id == entryId);
    if (index < 0) {
      throw const StoreCartException(
        'entry_not_found',
        'السطر ده مش موجود في السلة',
      );
    }
    if (quantity <= 0) {
      _entries.removeAt(index);
    } else {
      _entries[index] = _entries[index].copyWith(quantity: quantity);
    }
    await _persist();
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
    _hydrate();
    _entries.removeWhere((e) => e.id == entryId);
    await _persist();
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
      throw const StoreCartException('coupon_not_found', 'الكود ده مش موجود');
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
    _hydrate();
    _entries.clear();
    await _persist();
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
