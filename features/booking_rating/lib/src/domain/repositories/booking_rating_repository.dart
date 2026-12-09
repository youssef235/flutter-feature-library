import '../entities/review.dart';

abstract interface class BookingRatingRepository {
  Future<BookingReview> submit(String userId, BookingReview review);

  /// The reviews this customer already wrote, with the owner's reply.
  Future<List<BookingReview>> mine(String userId);
}

final class BookingRatingException implements Exception {
  const BookingRatingException(this.code, this.message);

  /// e.g. ALREADY_REVIEWED, INVALID.
  final String code;
  final String message;

  @override
  String toString() => 'BookingRatingException($code): $message';
}
