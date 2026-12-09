import '../../domain/entities/review.dart';
import '../../domain/repositories/booking_rating_repository.dart';

/// Offline reviews; one review per booking like the backend.
final class FakeBookingRatingRepository implements BookingRatingRepository {
  final List<BookingReview> saved = [];

  @override
  Future<BookingReview> submit(String userId, BookingReview review) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (saved.any((r) => r.bookingId == review.bookingId)) {
      throw const BookingRatingException(
        'ALREADY_REVIEWED',
        'قيّمت الحجز ده قبل كده',
      );
    }
    saved.add(review);
    return review;
  }

  @override
  Future<List<BookingReview>> mine(String userId) async =>
      List<BookingReview>.of(saved);
}
