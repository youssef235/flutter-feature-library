import '../../domain/entities/checkout.dart';
import '../../domain/entities/order.dart';

enum OrdersStatus { initial, loading, ready, placing, placed, failure }

/// Everything the checkout, confirm and orders screens render.
final class OrdersState {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.draft,
    this.lastPlaced,
    this.orders = const [],
    this.selected,
    this.errorMessage,
  });

  final OrdersStatus status;

  /// The open checkout, built by [OrdersCubit.beginCheckout].
  final CheckoutDraft? draft;

  /// The order whose confirmation screen is showing.
  final Order? lastPlaced;

  /// Order history, newest first.
  final List<Order> orders;

  /// The order the detail and tracking screens render.
  final Order? selected;

  final String? errorMessage;

  List<Order> get ongoing =>
      orders.where((o) => o.status.isOngoing).toList();

  List<Order> get past =>
      orders.where((o) => !o.status.isOngoing).toList();

  OrdersState copyWith({
    OrdersStatus? status,
    CheckoutDraft? Function()? draft,
    Order? lastPlaced,
    List<Order>? orders,
    Order? Function()? selected,
    String? errorMessage,
  }) =>
      OrdersState(
        status: status ?? this.status,
        draft: draft == null ? this.draft : draft(),
        lastPlaced: lastPlaced ?? this.lastPlaced,
        orders: orders ?? this.orders,
        selected: selected == null ? this.selected : selected(),
        errorMessage: errorMessage,
      );
}
