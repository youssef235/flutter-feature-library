import 'package:app_core/app_core.dart';

import '../../domain/entities/review.dart';
import '../../domain/repositories/booking_rating_repository.dart';
import '../dto/review_dto.dart';

/// Reviews against `/api/v1/booking-reviews/{userId}`.
final class SpringBootBookingRatingRepository
    implements BookingRatingRepository {
  const SpringBootBookingRatingRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<BookingReview> submit(String userId, BookingReview review) async {
    try {
      final json = await _apiClient.postJson(
        'booking-reviews/$userId',
        body: ReviewDto.requestJson(review),
      );
      return ReviewDto.fromJson(json);
    } on ApiException catch (e) {
      throw BookingRatingException(
        e.statusCode == 409 ? 'ALREADY_REVIEWED' : 'server',
        e.message,
      );
    }
  }

  @override
  Future<List<BookingReview>> mine(String userId) async {
    try {
      final json = await _apiClient.getJson('booking-reviews/$userId');
      return ReviewDto.listFromJson(json);
    } on ApiException catch (e) {
      throw BookingRatingException('server', e.message);
    }
  }
}
