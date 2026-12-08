import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_search_events.dart';
import '../../domain/entities/search_venue.dart';
import '../../domain/repositories/booking_search_repository.dart';

part 'booking_search_state.dart';

/// Coordinates the search screen (design b11). Pure UI + events.
final class BookingSearchCubit extends Cubit<BookingSearchState> {
  BookingSearchCubit({
    required BookingSearchRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const BookingSearchState());

  final BookingSearchRepository _repository;
  final EventBus _eventBus;

  Timer? _debounce;
  int _seq = 0;

  /// Search as you type: waits [debounce] after the last keystroke, then
  /// runs once. An older reply never overwrites a newer one.
  void onQueryChanged(
    String query, {
    Duration debounce = const Duration(milliseconds: 350),
  }) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => _run(query, state.sort));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }

  /// Entry point: the host may pre-fill a query.
  Future<void> searchFor(String query) {
    _debounce?.cancel();
    return _run(query, state.sort);
  }

  /// Re-runs the last search; the screen's retry button.
  Future<void> retry() => _run(state.query, state.sort);

  Future<void> setSort(SearchSort sort) => _run(state.query, sort);

  Future<void> _run(String query, SearchSort sort) async {
    final seq = ++_seq;
    // A new search starts from nothing: the counter and the list must never
    // show one search's count beside another search's results.
    emit(
      state.copyWith(
        status: BookingSearchStatus.loading,
        query: query,
        sort: sort,
        venues: const [],
        total: 0,
      ),
    );
    try {
      final r = await _repository.search(query, sort);
      if (seq != _seq || isClosed) return;
      emit(
        state.copyWith(
          status: BookingSearchStatus.ready,
          venues: r.venues,
          total: r.total,
          errorMessage: () => null,
        ),
      );
    } on BookingSearchException catch (e) {
      if (seq != _seq || isClosed) return;
      emit(
        state.copyWith(
          status: BookingSearchStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  void select(SearchVenue venue) => _eventBus.emit(
    BookingSearchVenueSelected(venueId: venue.id, venueName: venue.name),
  );
}
