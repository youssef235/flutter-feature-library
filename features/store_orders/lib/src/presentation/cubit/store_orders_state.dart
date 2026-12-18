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
    this.prescriptionStatus = StoreOrdersStatus.idle,
    this.prescriptionError,
  });

  final StoreOrdersStatus status;
  final List<StoreOrder> orders;
  final StoreOrdersTab tab;

  final StoreOrdersStatus detailStatus;
  final StoreOrderDetail? detail;
  final String? errorMessage;

  /// The prescription upload's own state, so a failed upload never blanks
  /// the order that is already on screen.
  final StoreOrdersStatus prescriptionStatus;
  final String? prescriptionError;

  StoreOrdersState copyWith({
    StoreOrdersStatus? status,
    List<StoreOrder>? orders,
    StoreOrdersTab? tab,
    StoreOrdersStatus? detailStatus,
    StoreOrderDetail? detail,
    String? Function()? errorMessage,
    StoreOrdersStatus? prescriptionStatus,
    String? prescriptionError,
  }) => StoreOrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    tab: tab ?? this.tab,
    detailStatus: detailStatus ?? this.detailStatus,
    detail: detail ?? this.detail,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    prescriptionStatus: prescriptionStatus ?? this.prescriptionStatus,
    prescriptionError: prescriptionError ?? this.prescriptionError,
  );
}
