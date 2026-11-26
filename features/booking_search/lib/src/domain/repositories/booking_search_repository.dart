import '../entities/search_venue.dart';

abstract interface class BookingSearchRepository {
  Future<SearchResults> search(String query, SearchSort sort);
}

final class BookingSearchException implements Exception {
  const BookingSearchException(this.message);

  final String message;

  @override
  String toString() => 'BookingSearchException: $message';
}
