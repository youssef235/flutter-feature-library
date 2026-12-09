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
    reply: (json['reply'] as String?) ?? '',
  );

  /// `GET /api/v1/booking-reviews/{userId}` answers `{reviews: [...]}`.
  static List<BookingReview> listFromJson(Map<String, dynamic> json) =>
      ((json['reviews'] as List<dynamic>?) ?? const [])
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
}
