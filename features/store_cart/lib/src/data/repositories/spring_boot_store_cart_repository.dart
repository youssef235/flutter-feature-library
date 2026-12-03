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
    404 => const StoreCartException('not_found', 'ده مش موجود'),
    400 => StoreCartException('invalid', e.message),
    _ => StoreCartException('server', e.message),
  };

  String _path(String userId) => 'store-cart/${Uri.encodeComponent(userId)}';

  @override
  Future<StoreCartView> view(String userId, ShippingMethod shipping) async {
    try {
      final json = await _apiClient.getJson(
        '${_path(userId)}?shipping=${shipping.wire}',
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
  }) async {
    try {
      final json = await _apiClient.postJson(
        '${_path(userId)}/items?shipping=${shipping.wire}',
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
    ShippingMethod shipping,
  ) async {
    try {
      // The live backend answers PATCH here; PUT gets a 405.
      final json = await _apiClient.patchJson(
        '${_path(userId)}/items/$entryId?shipping=${shipping.wire}',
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
    ShippingMethod shipping,
  ) async {
    try {
      final json = await _apiClient.deleteJson(
        '${_path(userId)}/items/$entryId?shipping=${shipping.wire}',
      );
      return StoreCartViewDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCartView> clear(String userId, ShippingMethod shipping) async {
    try {
      final json = await _apiClient.deleteJson(
        '${_path(userId)}?shipping=${shipping.wire}',
      );
      return StoreCartViewDto.fromJson(json).view;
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
  }) async {
    try {
      final json = await _apiClient.postJson(
        '${_path(userId)}/checkout',
        body: {
          'addressLabel': addressLabel,
          'shippingMethod': shipping.wire,
          if (paymentLabel != null) 'paymentLabel': paymentLabel,
        },
      );
      return StoreCheckoutDto.fromJson(json).result;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
