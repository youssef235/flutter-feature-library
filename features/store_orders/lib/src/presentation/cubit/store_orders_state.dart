part of 'store_orders_cubit.dart';

enum StoreOrdersStatus { idle, loading, ready, failure }

/// State for the orders list (s11) and the open tracking detail (s12).
final class StoreOrdersState {
  const StoreOrdersState({
    this.status = StoreOrdersStatus.idle,
    this.orders = const [],
    this.tab = StoreOrdersTab.all,
    this.detailStatus = StoreOrdersStatus.idle,
    this.detail,
    this.errorMessage,
  });

  final StoreOrdersStatus status;
  final List<StoreOrder> orders;
  final StoreOrdersTab tab;

  final StoreOrdersStatus detailStatus;
  final StoreOrderDetail? detail;
  final String? errorMessage;

  StoreOrdersState copyWith({
    StoreOrdersStatus? status,
    List<StoreOrder>? orders,
    StoreOrdersTab? tab,
    StoreOrdersStatus? detailStatus,
    StoreOrderDetail? detail,
    String? Function()? errorMessage,
  }) =>
      StoreOrdersState(
        status: status ?? this.status,
        orders: orders ?? this.orders,
        tab: tab ?? this.tab,
        detailStatus: detailStatus ?? this.detailStatus,
        detail: detail ?? this.detail,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
