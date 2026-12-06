part of 'store_cart_cubit.dart';

enum StoreCartStatus { loading, ready, failure }

/// Immutable view model for the s6 cart and s7 checkout screens.
final class StoreCartState {
  const StoreCartState({
    this.status = StoreCartStatus.loading,
    this.cart,
    this.userId,
    // Empty until the user writes it: an invented address would ship a real
    // order to a place nobody chose.
    this.addressLabel = '',
    this.paymentLabel = 'الدفع عند الاستلام',
    this.paymentMethods = const [],
    this.checkingOut = false,
    this.lastOrder,
    this.errorMessage,
  });

  final StoreCartStatus status;
  final StoreCartView? cart;
  final String? userId;

  /// The s7 selections; the designs' defaults stand in until an
  /// addresses / payment feature is mounted.
  final String addressLabel;
  final String paymentLabel;

  /// The methods the server actually offers this user, in its order. Empty
  /// means it offers none, and the cart keeps cash on delivery.
  final List<String> paymentMethods;

  final bool checkingOut;
  final StoreCheckoutResult? lastOrder;
  final String? errorMessage;

  StoreCartState copyWith({
    StoreCartStatus? status,
    StoreCartView? cart,
    String? userId,
    String? addressLabel,
    String? paymentLabel,
    List<String>? paymentMethods,
    bool? checkingOut,
    StoreCheckoutResult? Function()? lastOrder,
    String? Function()? errorMessage,
  }) => StoreCartState(
    status: status ?? this.status,
    cart: cart ?? this.cart,
    userId: userId ?? this.userId,
    addressLabel: addressLabel ?? this.addressLabel,
    paymentLabel: paymentLabel ?? this.paymentLabel,
    paymentMethods: paymentMethods ?? this.paymentMethods,
    checkingOut: checkingOut ?? this.checkingOut,
    lastOrder: lastOrder != null ? lastOrder() : this.lastOrder,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
