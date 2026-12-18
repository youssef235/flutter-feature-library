import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_order.dart';
import '../../domain/prescription_picker.dart';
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
    PrescriptionPicker? prescriptionPicker,
  }) : _repository = repository,
       _eventBus = eventBus,
       _picker = prescriptionPicker,
       super(const StoreOrdersState());

  final StoreOrdersRepository _repository;
  final EventBus _eventBus;

  /// Null when the host app mounted no picker: the upload is then hidden
  /// rather than shown and failing.
  final PrescriptionPicker? _picker;

  /// The account the orders on screen belong to.
  String? _userId;

  /// The last resort: anything the repository did not turn into a
  /// StoreOrdersException still ends on the screen's error state instead of
  /// leaving the spinner up.
  static const String _failed = 'حصل خطأ في تحميل الطلبات. جرّب تاني.';

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: loads the list under the current tab.
  Future<void> loadFor(String userId) async {
    _userId = userId;
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: StoreOrdersStatus.loading));
    try {
      final orders = await _repository.orders(userId, state.tab.wire);
      emit(state.copyWith(status: StoreOrdersStatus.ready, orders: orders));
    } on StoreOrdersException catch (e) {
      emit(
        state.copyWith(
          status: StoreOrdersStatus.failure,
          errorMessage: () => e.message,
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

  /// The s11 tab chips (الكل / قيد التوصيل / اتسلمت / ملغية).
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
          errorMessage: () => e.message,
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

  /// Whether this app can take a prescription photo at all.
  bool get canUploadPrescription => _picker != null;

  /// Asks the host for a photo and keeps it on the order on screen. A
  /// cancelled pick changes nothing; a refused photo leaves the order
  /// exactly as it was and says why.
  Future<void> uploadPrescription() async {
    final picker = _picker;
    final userId = _userId;
    final detail = state.detail;
    if (picker == null || userId == null || detail == null) return;
    final photo = await picker.pick();
    if (photo == null) return;
    emit(state.copyWith(prescriptionStatus: StoreOrdersStatus.loading));
    try {
      await _repository.attachPrescription(
        userId,
        detail.number,
        bytes: photo.bytes,
        contentType: photo.contentType,
      );
      final refreshed = await _repository.order(userId, detail.number);
      emit(
        state.copyWith(
          prescriptionStatus: StoreOrdersStatus.ready,
          detail: refreshed,
        ),
      );
    } on StoreOrdersException catch (e) {
      emit(
        state.copyWith(
          prescriptionStatus: StoreOrdersStatus.failure,
          prescriptionError: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          prescriptionStatus: StoreOrdersStatus.failure,
          prescriptionError: 'مش قادرين نرفع الصورة. جرّب تاني.',
        ),
      );
    }
  }

  /// The s11 card tap: opens the s12 tracking timeline.
  Future<void> openTracking(String userId, String number) async {
    _userId = userId;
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
          errorMessage: () => e.message,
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
