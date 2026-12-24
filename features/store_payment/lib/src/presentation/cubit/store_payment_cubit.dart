import '../../store_payment_strings.dart';
import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/payment_intent.dart';
import '../../domain/entities/store_payment.dart';
import '../../domain/repositories/store_payment_repository.dart';
import '../../store_payment_events.dart';

part 'store_payment_state.dart';

/// Coordinates the s9 payment screen. Pure UI + events (rule 12): the
/// confirmed choice goes out as StorePaymentCompleted; the cubit never
/// knows about checkout or orders.
final class StorePaymentCubit extends Cubit<StorePaymentState> {
  StorePaymentCubit({
    this.createOrder,
    required StorePaymentRepository repository,
    required EventBus eventBus,
    Duration pollInterval = const Duration(milliseconds: 2500),
    Duration pollTimeout = const Duration(seconds: 60),
  }) : _repository = repository,
       _eventBus = eventBus,
       _pollInterval = pollInterval,
       _pollTimeout = pollTimeout,
       super(const StorePaymentState());

  final StorePaymentRepository _repository;
  final EventBus _eventBus;

  /// Asks the host to place the store order this payment settles. The server
  /// takes the intent's amount from that order, so the order has to exist
  /// before the intent is created.
  final Future<String?> Function()? createOrder;

  /// How often the screen reads a pending intent (the contract asks for
  /// every 2-3 seconds) and how long it keeps asking before giving up.
  final Duration _pollInterval;
  final Duration _pollTimeout;

  String? _userId;
  var _stopPolling = false;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: the user's saved methods plus the order
  /// total this screen pays.
  Future<void> loadFor(
    String userId, {
    required double total,
    String? orderNumber,
  }) async {
    _userId = userId;
    _retryLoad = () => loadFor(userId, total: total);
    // Every open starts clean: a previous attempt's outcome must not greet
    // the user before they try again.
    emit(
      state.copyWith(
        status: StorePaymentStatus.loading,
        total: total,
        orderNumber: orderNumber,
        intent: () => null,
        phase: PaymentIntentPhase.none,
        intentError: () => null,
      ),
    );
    try {
      final methods = await _withRetry(() => _repository.methods(userId));
      // Paying online is the app's Paymob setup, not the customer's saved
      // cards. A saved card only preselects the card.
      final cardOnline = await _withRetry(() => _repository.cardOnline(userId));
      final hasCard = methods.any((m) => m.kind == StorePaymentKind.card);
      emit(
        state.copyWith(
          status: StorePaymentStatus.ready,
          methods: methods,
          cardOnline: cardOnline,
          choice: hasCard && cardOnline
              ? state.choice
              : StorePaymentChoice.cashOnDelivery,
        ),
      );
    } on StorePaymentException catch (e) {
      emit(
        state.copyWith(
          status: StorePaymentStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// Runs a read, giving a server-side failure one more try before it counts.
  ///
  /// The payment step is the last thing between the customer and the order:
  /// a first read that times out (a cold backend, a slow proxy) used to drop
  /// them on «تعذّر الاتصال بالسيرفر» with a button to press, on the step where
  /// giving up is most expensive. One silent retry costs a moment; the button
  /// is still there if the second try fails too. A refusal the server meant
  /// (404, 400, a provider saying no) is not retried.
  Future<T> _withRetry<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on StorePaymentException catch (e) {
      if (e.code != 'server') rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return read();
    }
  }

  Future<void> select(StorePaymentChoice choice) async {
    emit(state.copyWith(choice: choice));
    if (choice == StorePaymentChoice.installments && state.plans.isEmpty) {
      try {
        final plans = await _repository.installments(state.total);
        emit(
          state.copyWith(
            plans: plans,
            selectedMonths: () => plans.isEmpty ? null : plans.first.months,
          ),
        );
      } on StorePaymentException catch (e) {
        emit(state.copyWith(errorMessage: () => e.message));
      }
    }
  }

  void selectInstallment(int months) =>
      emit(state.copyWith(selectedMonths: () => months));

  /// The s9 ادفع tap. Cash on delivery needs no gateway, so it confirms
  /// straight away; anything paid online creates an intent first and only
  /// confirms when the gateway's state reads PAID — never before.
  Future<void> pay() async {
    if (state.paying || state.total <= 0) return;
    if (state.choice == StorePaymentChoice.wallet ||
        state.choice == StorePaymentChoice.installments) {
      // Neither is wired to a gateway yet, so nothing may claim a payment
      // happened. The screen shows both as unavailable.
      return;
    }
    if (state.choice == StorePaymentChoice.cashOnDelivery) {
      emit(state.copyWith(paying: true));
      _confirm();
      return;
    }
    var orderNumber = state.orderNumber;
    if (orderNumber == null || orderNumber.isEmpty) {
      orderNumber = await createOrder?.call();
    }
    if (orderNumber == null || orderNumber.isEmpty) {
      emit(
        state.copyWith(
          intentError: () => StorePaymentStrings.forAppLanguage.intentFailed,
        ),
      );
      return;
    }
    await startCheckout(
      orderNumber: orderNumber,
      amountMinor: (state.total * 100).round(),
    );
  }

  /// Emits StorePaymentCompleted for the chosen method and closes the
  /// screen's paying state.
  void _confirm() {
    final months = state.choice == StorePaymentChoice.installments
        ? state.selectedMonths
        : null;
    final plan = months == null
        ? null
        : state.plans.where((p) => p.months == months).firstOrNull;
    _eventBus.emit(
      StorePaymentCompleted(
        methodLabel: state.selectedLabel,
        total: state.total,
        installmentMonths: months,
        monthlyAmount: plan?.monthlyAmount,
      ),
    );
    emit(state.copyWith(paying: false, completed: true));
  }

  /// Creates a payment intent for [amountMinor] (piasters) and starts
  /// reading its state. The gateway's webhook never reaches the app, so
  /// this GET is the only source of truth for the outcome.
  Future<void> startCheckout({
    required String orderNumber,
    int? amountMinor,
    String? description,
  }) async {
    final userId = _userId;
    if (userId == null ||
        state.phase == PaymentIntentPhase.creating ||
        state.phase == PaymentIntentPhase.waiting) {
      return;
    }
    _stopPolling = false;
    emit(
      state.copyWith(
        phase: PaymentIntentPhase.creating,
        intent: () => null,
        intentError: () => null,
      ),
    );
    try {
      final intent = await _repository.createIntent(
        userId,
        orderNumber: orderNumber,
        amountMinor: amountMinor,
        description: description,
      );
      if (isClosed) return;
      emit(
        state.copyWith(intent: () => intent, phase: _phaseOf(intent.status)),
      );
      _eventBus.emit(PaymentCheckoutRequested(intent.checkoutUrl, intent.id));
      unawaited(_pollIntent(userId));
    } on StorePaymentException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          phase: PaymentIntentPhase.none,
          intentError: () => e.message,
        ),
      );
    }
  }

  /// The user closed the payment screen: stop asking. The intent keeps its
  /// last known state; nothing is invented.
  void stopPolling() => _stopPolling = true;

  Future<void> _pollIntent(String userId) async {
    final started = DateTime.now();
    while (!isClosed && !_stopPolling) {
      final current = state.intent;
      if (current == null || current.isFinal) return;
      if (DateTime.now().difference(started) >= _pollTimeout) {
        emit(state.copyWith(phase: PaymentIntentPhase.timedOut));
        return;
      }
      await Future<void>.delayed(_pollInterval);
      if (isClosed || _stopPolling) return;
      try {
        final fresh = await _repository.intent(userId, current.id);
        if (isClosed || _stopPolling) return;
        emit(
          state.copyWith(
            intent: () => fresh,
            phase: _phaseOf(fresh.status),
            intentError: () => null,
          ),
        );
        if (fresh.status == PaymentIntentStatus.paid) {
          _confirm();
          return;
        }
        if (fresh.isFinal) return;
      } on StorePaymentException catch (e) {
        if (isClosed || _stopPolling) return;
        // A failed read is not a failed payment: keep the intent and the
        // last known state, and keep asking until the deadline.
        emit(state.copyWith(intentError: () => e.message));
      }
    }
  }

  static PaymentIntentPhase _phaseOf(PaymentIntentStatus status) =>
      switch (status) {
        PaymentIntentStatus.pending => PaymentIntentPhase.waiting,
        PaymentIntentStatus.paid => PaymentIntentPhase.paid,
        PaymentIntentStatus.failed => PaymentIntentPhase.failed,
        PaymentIntentStatus.canceled => PaymentIntentPhase.canceled,
      };
}
