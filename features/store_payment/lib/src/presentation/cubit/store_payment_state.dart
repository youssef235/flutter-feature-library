part of 'store_payment_cubit.dart';

enum StorePaymentStatus { loading, ready, failure }

/// Which s9 option is selected.
enum StorePaymentChoice { savedCard, cashOnDelivery, wallet, installments }

/// Immutable view model for the s9 payment screen.
final class StorePaymentState {
  const StorePaymentState({
    this.status = StorePaymentStatus.loading,
    this.methods = const [],
    this.total = 0,
    this.choice = StorePaymentChoice.savedCard,
    this.plans = const [],
    this.selectedMonths,
    this.paying = false,
    this.completed = false,
    this.errorMessage,
  });

  final StorePaymentStatus status;
  final List<StorePaymentMethod> methods;

  /// The order total this screen pays (إجمالي الطلب).
  final double total;
  final StorePaymentChoice choice;
  final List<InstallmentPlan> plans;
  final int? selectedMonths;
  final bool paying;
  final bool completed;
  final String? errorMessage;

  /// The selected option's display label for the completion event.
  String get selectedLabel => switch (choice) {
        StorePaymentChoice.savedCard =>
          methods.isNotEmpty ? methods.first.title : 'البطاقة',
        StorePaymentChoice.cashOnDelivery => 'الدفع عند الاستلام',
        StorePaymentChoice.wallet => 'محفظة إلكترونية',
        StorePaymentChoice.installments => 'تقسيط',
      };

  StorePaymentState copyWith({
    StorePaymentStatus? status,
    List<StorePaymentMethod>? methods,
    double? total,
    StorePaymentChoice? choice,
    List<InstallmentPlan>? plans,
    int? Function()? selectedMonths,
    bool? paying,
    bool? completed,
    String? Function()? errorMessage,
  }) =>
      StorePaymentState(
        status: status ?? this.status,
        methods: methods ?? this.methods,
        total: total ?? this.total,
        choice: choice ?? this.choice,
        plans: plans ?? this.plans,
        selectedMonths:
            selectedMonths != null ? selectedMonths() : this.selectedMonths,
        paying: paying ?? this.paying,
        completed: completed ?? this.completed,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
