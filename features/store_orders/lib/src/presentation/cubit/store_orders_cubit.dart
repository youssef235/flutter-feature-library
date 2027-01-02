import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../store_orders_strings.dart';
import '../../domain/entities/store_order.dart';
import '../../domain/repositories/store_orders_repository.dart';
import '../../store_orders_events.dart';

part 'store_orders_state.dart';

/// Coordinates the store orders list (design s11) and the tracking
/// timeline (design s12). Pure UI + events (rule 12): opening a
/// timeline goes out as StoreOrderTrackingViewed; the cubit never knows
/// about catalog or payment features.
final class StoreOrdersCubit extends Cubit<StoreOrdersState> {
  StoreOrdersCubit({
    required StoreOrdersRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreOrdersState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(StoreOrdersException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = StoreOrdersStrings.forAppLanguage;
    return switch (e.code) {
      final code when code.endsWith('not_found') => s.notFound,
      _ => e.message,
    };
  }


  final StoreOrdersRepository _repository;
  final EventBus _eventBus;

  /// The last resort: anything the repository did not turn into a
  /// StoreOrdersException still ends on the screen's error state instead of
  /// leaving the spinner up.
  static String get _failed => StoreOrdersStrings.forAppLanguage.loadFailed;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: loads the list under the current tab.
  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: StoreOrdersStatus.loading));
    try {
      final orders = await _repository.orders(userId, state.tab.wire);
      emit(state.copyWith(status: StoreOrdersStatus.ready, orders: orders));
    } on StoreOrdersException catch (e) {
      emit(
        state.copyWith(
          status: StoreOrdersStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: StoreOrdersStatus.failure,
          errorMessage: () => _failed,
        ),
      );
    }
  }

  /// The s11 tab chips (الكل / قيد التوصيل / تم التسليم / ملغية).
  Future<void> selectTab(String userId, StoreOrdersTab tab) async {
    if (tab == state.tab) return;
    emit(state.copyWith(tab: tab, status: StoreOrdersStatus.loading));
    try {
      final orders = await _repository.orders(userId, tab.wire);
      emit(state.copyWith(status: StoreOrdersStatus.ready, orders: orders));
    } on StoreOrdersException catch (e) {
      emit(
        state.copyWith(
          status: StoreOrdersStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: StoreOrdersStatus.failure,
          errorMessage: () => _failed,
        ),
      );
    }
  }

  /// The s11 card tap: opens the s12 tracking timeline.
  Future<void> openTracking(String userId, String number) async {
    _retryLoad = () => openTracking(userId, number);
    emit(state.copyWith(detailStatus: StoreOrdersStatus.loading));
    _eventBus.emit(StoreOrderTrackingViewed(orderNumber: number));
    try {
      final detail = await _repository.order(userId, number);
      emit(
        state.copyWith(detailStatus: StoreOrdersStatus.ready, detail: detail),
      );
    } on StoreOrdersException catch (e) {
      emit(
        state.copyWith(
          detailStatus: StoreOrdersStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          detailStatus: StoreOrdersStatus.failure,
          errorMessage: () => _failed,
        ),
      );
    }
  }
}
