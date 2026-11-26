import '../../domain/entities/review.dart';

/// camelCase mirror of the backend review payloads.
final class ReviewDto {
  const ReviewDto._();

  static Map<String, dynamic> requestJson(BookingReview r) => {
        'bookingId': r.bookingId,
        'stars': r.stars,
        'tags': r.tags,
        'comment': r.comment,
        'tipEgp': r.tipEgp,
      };

  static BookingReview fromJson(Map<String, dynamic> json) => BookingReview(
        bookingId: json['bookingId'] as String,
        stars: (json['stars'] as num).toInt(),
        tags: (json['tags'] as List<dynamic>).cast<String>(),
        comment: (json['comment'] as String?) ?? '',
        tipEgp: (json['tipEgp'] as num).toInt(),
      );
}
