import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../coupons_events.dart';
import '../../domain/entities/coupon.dart';
import '../../domain/repositories/coupons_repository.dart';

part 'coupons_state.dart';

/// Coordinates the coupon wallet (design ro2): load active + expired
/// coupons and the progress card, and mark a coupon used. Pure UI +
/// events (rule 12): the cubit never knows about checkout or orders.
final class CouponsCubit extends Cubit<CouponsState> {
  CouponsCubit({
    required CouponsRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const CouponsState());

  final CouponsRepository _repository;
  final EventBus _eventBus;
  String? _userId;

  String? get userId => _userId;

  Future<void> loadFor(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: CouponsStatus.loading));
    await _reload();
  }

  Future<void> _reload() async {
    try {
      final wallet = await _repository.wallet(_requireUser());
      emit(
        CouponsState(
          status: CouponsStatus.ready,
          active: wallet.active,
          expired: wallet.expired,
          progress: wallet.progress,
        ),
      );
    } on CouponsException catch (e) {
      emit(
        state.copyWith(
          status: CouponsStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// "استخدام" on an active coupon. Returns false with a failure state
  /// when the server refuses (unknown / expired / already used).
  Future<bool> use(String code) async {
    emit(state.copyWith(status: CouponsStatus.submitting));
    try {
      final used = await _repository.use(_requireUser(), code);
      await _reload();
      _eventBus.emit(CouponUsed(code: used.code, title: used.title));
      return true;
    } on CouponsException catch (e) {
      emit(
        state.copyWith(
          status: CouponsStatus.failure,
          errorMessage: () => e.message,
        ),
      );
      return false;
    }
  }

  String _requireUser() {
    final userId = _userId;
    if (userId == null) {
      throw const CouponsException(
        'not_loaded',
        'loadFor(userId) must run first',
      );
    }
    return userId;
  }
}
