import '../entities/order_rating.dart';

/// Per-user rating persistence; one rating per order.
abstract interface class RatingsRepository {
  /// Submits a rating; the server rejects a second one for the order.
  Future<OrderRating> submit(String userId, OrderRating rating);

  /// Null when the order has no rating yet.
  Future<OrderRating?> ratingOf(String userId, int orderId);
}

/// Domain failure for the rating feature; [message] is user-presentable.
final class RatingsException implements Exception {
  const RatingsException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'RatingsException($code): $message';
}
