import '../entities/store_cart.dart';

/// Store cart persistence + checkout, per user. The backend resolves
/// prices server-side; the client never sends a price.
abstract interface class StoreCartRepository {
  Future<StoreCartView> view(String userId, ShippingMethod shipping);

  Future<StoreCartView> add(
    String userId, {
    required String productId,
    required int quantity,
    String? sizeLabel,
    String? colorLabel,
    required ShippingMethod shipping,
  });

  /// Quantity 0 removes the line.
  Future<StoreCartView> changeQuantity(
    String userId,
    String entryId,
    int quantity,
    ShippingMethod shipping,
  );

  Future<StoreCartView> remove(
    String userId,
    String entryId,
    ShippingMethod shipping,
  );

  Future<StoreCartView> clear(String userId, ShippingMethod shipping);

  Future<StoreCheckoutResult> checkout(
    String userId, {
    required String addressLabel,
    required ShippingMethod shipping,
    String? paymentLabel,
  });
}

/// Domain failure for the store cart; [message] is user-presentable.
final class StoreCartException implements Exception {
  const StoreCartException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreCartException($code): $message';
}
