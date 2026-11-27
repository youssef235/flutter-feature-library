import 'package:app_core/app_core.dart';

import '../../domain/entities/order_rating.dart';
import '../../domain/repositories/ratings_repository.dart';
import '../dto/rating_dto.dart';

/// Ratings repository against the platform backend
/// (`/api/v1/ratings/{userId}`).
final class SpringBootRatingsRepository implements RatingsRepository {
  const SpringBootRatingsRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<OrderRating> submit(String userId, OrderRating rating) async {
    try {
      final json = await _apiClient.postJson(
        'ratings/$userId',
        body: RatingDto.of(rating).toJson(),
      );
      return RatingDto.fromJson(json).rating;
    } on ApiException catch (e) {
      throw RatingsException('server', e.message);
    }
  }

  @override
  Future<OrderRating?> ratingOf(String userId, int orderId) async {
    try {
      final json = await _apiClient.getJson('ratings/$userId/$orderId');
      return RatingDto.fromJson(json).rating;
    } on ApiException {
      return null; // 404 means "not rated yet".
    }
  }
}
