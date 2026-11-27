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

  /// Entry point: the host may pre-fill a query.
  Future<void> searchFor(String query) => _run(query, state.sort);

  /// Re-runs the last search; the screen's retry button.
  Future<void> retry() => _run(state.query, state.sort);

  Future<void> setSort(SearchSort sort) => _run(state.query, sort);

  Future<void> _run(String query, SearchSort sort) async {
    emit(
      state.copyWith(
        status: BookingSearchStatus.loading,
        query: query,
        sort: sort,
      ),
    );
    try {
      final r = await _repository.search(query, sort);
      emit(
        state.copyWith(
          status: BookingSearchStatus.ready,
          venues: r.venues,
          errorMessage: () => null,
        ),
      );
    } on BookingSearchException catch (e) {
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
