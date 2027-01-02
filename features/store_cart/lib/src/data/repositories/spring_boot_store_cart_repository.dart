import 'package:app_core/app_core.dart';

import '../../domain/entities/store_cart.dart';
import '../../domain/repositories/store_cart_repository.dart';
import '../dto/store_cart_dto.dart';

/// Store cart repository against the platform backend
/// (`/api/v1/store-cart/{userId}`).
final class SpringBootStoreCartRepository implements StoreCartRepository {
  const SpringBootStoreCartRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  StoreCartException _failure(ApiException e) => switch (e.statusCode) {
    404 => const StoreCartException('not_found', 'هذا غير موجود'),
    400 => StoreCartException('invalid', e.message),
    _ => StoreCartException('server', e.message),
  };

  String _path(String userId) => 'store-cart/${Uri.encodeComponent(userId)}';

  /// The city is optional on every cart route: without it the server answers
  /// the delivery price it cannot quote yet instead of a wrong one.
  String _city(String? cityId) =>
      cityId == null || cityId.isEmpty
          ? ''
          : '&city=${Uri.encodeComponent(cityId)}';

  @override
  Future<List<StoreShippingCity>> cities() async {
    try {
      final json = await _apiClient.getJson('store-shipping/cities');
      final raw = json['cities'];
      return [
        if (raw is List)
          for (final e in raw)
            if (e is Map<String, dynamic>) StoreShippingCity.fromJson(e),
      ];
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> view(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.getJson(
        '${_path(userId)}?shipping=${shipping.wire}${_city(cityId)}',
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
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
    try {
      final json = await _apiClient.postJson(
        '${_path(userId)}/items?shipping=${shipping.wire}${_city(cityId)}',
        body: {
          'productId': productId,
          'quantity': quantity,
          if (sizeLabel != null) 'sizeLabel': sizeLabel,
          if (colorLabel != null) 'colorLabel': colorLabel,
        },
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> changeQuantity(
    String userId,
    String entryId,
    int quantity,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    try {
      // The live backend answers PATCH here; PUT gets a 405.
      final json = await _apiClient.patchJson(
        '${_path(userId)}/items/$entryId?shipping=${shipping.wire}'
        '${_city(cityId)}',
        body: {'quantity': quantity},
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> remove(
    String userId,
    String entryId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.deleteJson(
        '${_path(userId)}/items/$entryId?shipping=${shipping.wire}'
        '${_city(cityId)}',
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> applyCoupon(
    String userId,
    String code,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.postJson(
        '${_path(userId)}/coupon?shipping=${shipping.wire}${_city(cityId)}',
        body: {'code': code},
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      // 404 is the server's COUPON_NOT_FOUND: the code is not one it honours.
      if (e.statusCode == 404) {
        throw const StoreCartException('coupon_not_found', 'هذا الكود غير موجود');
      }
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> removeCoupon(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.deleteJson(
        '${_path(userId)}/coupon?shipping=${shipping.wire}${_city(cityId)}',
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> clear(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.deleteJson(
        '${_path(userId)}?shipping=${shipping.wire}${_city(cityId)}',
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<StoreAddress>> addresses(String userId) async {
    try {
      final json = await _apiClient.getJson(
        'addresses/${Uri.encodeComponent(userId)}',
      );
      final raw = json['addresses'];
      return [
        if (raw is List)
          for (final e in raw)
            if (e is Map<String, dynamic>) StoreAddress.fromJson(e),
      ];
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreAddress> saveAddress(
    String userId, {
    required String details,
    required String phone,
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'addresses/${Uri.encodeComponent(userId)}',
        body: {
          'label': 'المنزل',
          'details': details,
          'phone': phone,
          if (cityId != null && cityId.isNotEmpty) 'cityId': cityId,
        },
      );
      return StoreAddress.fromJson(json);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCheckoutResult> checkout(
    String userId, {
    required String addressLabel,
    required ShippingMethod shipping,
    String? paymentLabel,
    String? cityId,
  }) async {
    try {
      final json = await _apiClient.postJson(
        '${_path(userId)}/checkout',
        body: {
          'addressLabel': addressLabel,
          'shippingMethod': shipping.wire,
          if (paymentLabel != null) 'paymentLabel': paymentLabel,
          if (cityId != null && cityId.isNotEmpty) 'cityId': cityId,
        },
      );
      return StoreCheckoutDto.fromJson(json).result;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
