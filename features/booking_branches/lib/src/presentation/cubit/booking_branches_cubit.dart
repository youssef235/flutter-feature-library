import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_branches_events.dart';
import '../../domain/entities/branch.dart';
import '../../domain/repositories/booking_branches_repository.dart';

part 'booking_branches_state.dart';

/// Coordinates the branch map (design bo1). Pure UI + events.
final class BookingBranchesCubit extends Cubit<BookingBranchesState> {
  BookingBranchesCubit({
    required BookingBranchesRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const BookingBranchesState());

  final BookingBranchesRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  Future<void> load() async {
    _retryLoad = () => load();
    emit(state.copyWith(status: BookingBranchesStatus.loading));
    try {
      final items = await _repository.list();
      emit(
        state.copyWith(
          status: BookingBranchesStatus.ready,
          branches: items,
          selectedId: items.isEmpty ? null : items.first.id,
          errorMessage: () => null,
        ),
      );
    } on BookingBranchesException catch (e) {
      emit(
        state.copyWith(
          status: BookingBranchesStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  void select(String branchId) => emit(state.copyWith(selectedId: branchId));

  void requestBooking() {
    final b = state.selected;
    if (b != null) {
      _eventBus.emit(
        BookingBranchBookRequested(branchId: b.id, branchName: b.name),
      );
    }
  }

  void requestDirections() {
    final b = state.selected;
    if (b != null) {
      _eventBus.emit(
        BookingBranchDirectionsRequested(
          branchId: b.id,
          address: b.address,
          lat: b.lat,
          lon: b.lon,
        ),
      );
    }
  }
}
