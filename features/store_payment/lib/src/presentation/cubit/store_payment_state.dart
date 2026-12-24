part of 'store_payment_cubit.dart';

enum StorePaymentStatus { loading, ready, failure }

/// Where a payment intent stands on the screen. PENDING keeps the screen
/// asking; PAID, FAILED and CANCELED never change again.
enum PaymentIntentPhase {
  none,
  creating,
  waiting,
  paid,
  failed,
  canceled,
  timedOut,
}

/// Which s9 option is selected.
enum StorePaymentChoice { savedCard, cashOnDelivery, wallet, installments }

/// Immutable view model for the s9 payment screen.
final class StorePaymentState {
  const StorePaymentState({
    this.status = StorePaymentStatus.loading,
    this.methods = const [],
    this.cardOnline = false,
    this.total = 0,
    this.orderNumber,
    this.choice = StorePaymentChoice.savedCard,
    this.plans = const [],
    this.selectedMonths,
    this.paying = false,
    this.completed = false,
    this.errorMessage,
    this.intent,
    this.phase = PaymentIntentPhase.none,
    this.intentError,
  });

  final StorePaymentStatus status;

  /// The store order this payment settles; the intent is created from it.
  final String? orderNumber;
  final List<StorePaymentMethod> methods;

  /// The app's Paymob setup, from the server. The only thing that decides
  /// whether the card option is offered.
  final bool cardOnline;

  /// The order total this screen pays (إجمالي الطلب).
  final double total;
  final StorePaymentChoice choice;
  final List<InstallmentPlan> plans;
  final int? selectedMonths;
  final bool paying;
  final bool completed;
  final String? errorMessage;

  /// The live payment intent, once one was created.
  final PaymentIntent? intent;
  final PaymentIntentPhase phase;

  /// Why the last intent call failed; the screen shows it without losing
  /// the intent it already has.
  final String? intentError;

  /// The selected option's display label for the completion event.
  String get selectedLabel {
    final t = StorePaymentStrings.forAppLanguage;
    return switch (choice) {
      // The card is typed on Paymob's own checkout page, so the label names the
      // card payment, not a saved card the app would have charged.
      StorePaymentChoice.savedCard => t.choiceSavedCard,
      StorePaymentChoice.cashOnDelivery => t.cashOnDelivery,
      StorePaymentChoice.wallet => t.choiceWallet,
      StorePaymentChoice.installments => t.choiceInstallments,
    };
  }

  StorePaymentState copyWith({
    StorePaymentStatus? status,
    List<StorePaymentMethod>? methods,
    bool? cardOnline,
    String? orderNumber,
    double? total,
    StorePaymentChoice? choice,
    List<InstallmentPlan>? plans,
    int? Function()? selectedMonths,
    bool? paying,
    bool? completed,
    String? Function()? errorMessage,
    PaymentIntent? Function()? intent,
    PaymentIntentPhase? phase,
    String? Function()? intentError,
  }) => StorePaymentState(
    status: status ?? this.status,
    methods: methods ?? this.methods,
    cardOnline: cardOnline ?? this.cardOnline,
    orderNumber: orderNumber ?? this.orderNumber,
    total: total ?? this.total,
    choice: choice ?? this.choice,
    plans: plans ?? this.plans,
    selectedMonths: selectedMonths != null
        ? selectedMonths()
        : this.selectedMonths,
    paying: paying ?? this.paying,
    completed: completed ?? this.completed,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    intent: intent != null ? intent() : this.intent,
    phase: phase ?? this.phase,
    intentError: intentError != null ? intentError() : this.intentError,
  );
}
