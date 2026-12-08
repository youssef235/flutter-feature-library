part of 'booking_search_cubit.dart';

enum BookingSearchStatus { idle, loading, ready, failure }

final class BookingSearchState {
  const BookingSearchState({
    this.status = BookingSearchStatus.idle,
    this.query = '',
    this.sort = SearchSort.nearest,
    this.venues = const [],
    this.total = 0,
    this.errorMessage,
  });

  final BookingSearchStatus status;
  final String query;
  final SearchSort sort;
  final List<SearchVenue> venues;

  /// The server's own count for this query.
  final int total;
  final String? errorMessage;

  BookingSearchState copyWith({
    BookingSearchStatus? status,
    String? query,
    SearchSort? sort,
    List<SearchVenue>? venues,
    int? total,
    String? Function()? errorMessage,
  }) => BookingSearchState(
    status: status ?? this.status,
    query: query ?? this.query,
    sort: sort ?? this.sort,
    venues: venues ?? this.venues,
    total: total ?? this.total,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
