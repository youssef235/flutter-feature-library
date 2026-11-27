import 'package:app_core/app_core.dart';

import '../../domain/entities/search_venue.dart';
import '../../domain/repositories/booking_search_repository.dart';
import '../dto/search_dto.dart';

/// Search against `/api/v1/booking-search?q=&sort=`.
final class SpringBootBookingSearchRepository
    implements BookingSearchRepository {
  const SpringBootBookingSearchRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<SearchResults> search(String query, SearchSort sort) async {
    try {
      final json = await _apiClient.getJson(
        'booking-search?q=${Uri.encodeQueryComponent(query)}&sort=${sort.name}',
      );
      return SearchDto.fromJson(json);
    } on ApiException catch (e) {
      throw BookingSearchException(e.message);
    }
  }
}
