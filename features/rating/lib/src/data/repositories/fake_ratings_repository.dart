import '../../domain/entities/order_rating.dart';
import '../../domain/repositories/ratings_repository.dart';

/// In-memory ratings for offline runs and tests: one rating per order,
/// a duplicate is rejected like the server's 409. Zero-latency fakes
/// keep the composition harness deterministic.
final class FakeRatingsRepository implements RatingsRepository {
  FakeRatingsRepository();

  final Map<String, OrderRating> _ratings = {};

  String _key(String userId, int orderId) => '$userId:$orderId';

  @override
  Future<OrderRating> submit(String userId, OrderRating rating) {
    if (_ratings.containsKey(_key(userId, rating.orderId))) {
      throw const RatingsException(
          'already_rated', 'قيّمت الطلب ده قبل كده.');
    }
    _ratings[_key(userId, rating.orderId)] = rating;
    return Future.value(rating);
  }

  @override
  Future<OrderRating?> ratingOf(String userId, int orderId) =>
      Future.value(_ratings[_key(userId, orderId)]);
}
