import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_coupon.dart';
import '../../domain/repositories/store_coupons_repository.dart';
import '../../store_coupons_events.dart';
import '../../store_coupons_strings.dart';

part 'store_coupons_state.dart';

/// Coordinates the store coupon wallet (design so2). Pure UI + events
/// (rule 12): a successful استخدام goes out as StoreCouponUsed; the
/// cubit never knows about checkout.
final class StoreCouponsCubit extends Cubit<StoreCouponsState> {
  StoreCouponsCubit({
    required StoreCouponsRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreCouponsState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(StoreCouponsException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = StoreCouponsStrings.forAppLanguage;
    return switch (e.code) {
      'not_found' => s.notFound,
      'already_used' => s.alreadyUsed,
      'expired' => s.expired,
      _ => e.message,
    };
  }


  final StoreCouponsRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: loads both sections.
  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: StoreCouponsStatus.loading));
    try {
      final available = await _repository.available(userId);
      final history = await _repository.history(userId);
      emit(
        state.copyWith(
          status: StoreCouponsStatus.ready,
          available: available,
          history: history,
        ),
      );
    } on StoreCouponsException catch (e) {
      emit(
        state.copyWith(
          status: StoreCouponsStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// The استخدام tap: one-shot; failures surface in place.
  Future<void> use(String userId, String code) async {
    if (state.usingCode != null) return;
    emit(state.copyWith(usingCode: () => code));
    try {
      final used = await _repository.use(userId, code);
      final available = state.available
          .where((c) => c.code != code)
          .toList(growable: false);
      final history = [used, ...state.history];
      _eventBus.emit(StoreCouponUsed(code: used.code, title: used.title));
      emit(
        state.copyWith(
          available: available,
          history: history,
          usingCode: () => null,
        ),
      );
    } on StoreCouponsException catch (e) {
      emit(
        state.copyWith(usingCode: () => null, errorMessage: () => _failure(e)),
      );
    }
  }
}
