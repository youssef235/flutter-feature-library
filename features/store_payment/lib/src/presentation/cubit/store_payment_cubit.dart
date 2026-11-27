import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_payment.dart';
import '../../domain/repositories/store_payment_repository.dart';
import '../../store_payment_events.dart';

part 'store_payment_state.dart';

/// Coordinates the s9 payment screen. Pure UI + events (rule 12): the
/// confirmed choice goes out as StorePaymentCompleted; the cubit never
/// knows about checkout or orders.
final class StorePaymentCubit extends Cubit<StorePaymentState> {
  StorePaymentCubit({
    required StorePaymentRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StorePaymentState());

  final StorePaymentRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: the user's saved methods plus the order
  /// total this screen pays.
  Future<void> loadFor(String userId, {required double total}) async {
    _retryLoad = () => loadFor(userId, total: total);
    emit(state.copyWith(status: StorePaymentStatus.loading, total: total));
    try {
      final methods = await _repository.methods(userId);
      emit(state.copyWith(status: StorePaymentStatus.ready, methods: methods));
    } on StorePaymentException catch (e) {
      emit(
        state.copyWith(
          status: StorePaymentStatus.failure,
          errorMessage: () => e.message,
        ),
      );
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

  /// The s9 ادفع tap: confirms the choice and emits StorePaymentCompleted.
  Future<void> pay() async {
    if (state.paying || state.total <= 0) return;
    emit(state.copyWith(paying: true));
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
}
