import '../../domain/entities/cart.dart';

enum CartStatus { initial, loading, ready, failure }

/// Everything the cart screen renders; totals come from [Cart].
final class CartState {
  const CartState({
    this.status = CartStatus.initial,
    this.cart = const Cart(),
    this.errorMessage,
    this.couponError,
  });

  final CartStatus status;
  final Cart cart;
  final String? errorMessage;

  /// Shown next to the promo field after a rejected code.
  final String? couponError;

  CartState copyWith({
    CartStatus? status,
    Cart? cart,
    String? errorMessage,
    String? Function()? couponError,
  }) =>
      CartState(
        status: status ?? this.status,
        cart: cart ?? this.cart,
        errorMessage: errorMessage,
        couponError: couponError == null ? this.couponError : couponError(),
      );
}
