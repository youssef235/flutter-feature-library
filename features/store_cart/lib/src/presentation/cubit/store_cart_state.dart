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
    this.cities = const [],
    this.addresses = const [],
    this.selectedCity,
    this.checkingOut = false,
    this.lastOrder,
    this.errorMessage,
    this.couponBusy = false,
    this.couponError,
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

  /// The cities the app delivers to, as the server listed them. Empty means
  /// the owner has not added one yet, and delivery has no price.
  final List<StoreShippingCity> cities;

  /// The addresses the server holds for this user; a checkout picks one of
  /// them or saves a new one.
  final List<StoreAddress> addresses;

  /// The city the customer picked; the delivery price is the server's for it.
  final StoreShippingCity? selectedCity;

  final bool checkingOut;
  final StoreCheckoutResult? lastOrder;
  final String? errorMessage;

  /// True while the server is checking a coupon code, so the button waits
  /// instead of sending the same code twice.
  final bool couponBusy;

  /// The server's own words when it refused the code; the cart stays as it is.
  final String? couponError;

  StoreCartState copyWith({
    StoreCartStatus? status,
    StoreCartView? cart,
    String? userId,
    String? addressLabel,
    String? paymentLabel,
    List<String>? paymentMethods,
    List<StoreShippingCity>? cities,
    List<StoreAddress>? addresses,
    StoreShippingCity? Function()? selectedCity,
    bool? checkingOut,
    StoreCheckoutResult? Function()? lastOrder,
    String? Function()? errorMessage,
    bool? couponBusy,
    String? Function()? couponError,
  }) => StoreCartState(
    status: status ?? this.status,
    cart: cart ?? this.cart,
    userId: userId ?? this.userId,
    addressLabel: addressLabel ?? this.addressLabel,
    paymentLabel: paymentLabel ?? this.paymentLabel,
    paymentMethods: paymentMethods ?? this.paymentMethods,
    cities: cities ?? this.cities,
    addresses: addresses ?? this.addresses,
    selectedCity: selectedCity != null ? selectedCity() : this.selectedCity,
    checkingOut: checkingOut ?? this.checkingOut,
    lastOrder: lastOrder != null ? lastOrder() : this.lastOrder,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    couponBusy: couponBusy ?? this.couponBusy,
    couponError: couponError != null ? couponError() : this.couponError,
  );
}
