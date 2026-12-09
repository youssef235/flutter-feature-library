/// The five criteria chips of design b10, in order.
const List<String> reviewTags = [
  'النضافة',
  'الدقة في الميعاد',
  'السعر',
  'المعاملة',
  'جودة القصة',
];

/// Tip choices in EGP; 0 is لأ.
const List<int> tipChoices = [10, 20, 30, 0];

/// What the host hands over to start a review.
final class ReviewTarget {
  const ReviewTarget({
    required this.bookingId,
    required this.title,
    required this.subtitle,
  });

  final String bookingId;
  final String title;
  final String subtitle;
}

final class BookingReview {
  const BookingReview({
    required this.bookingId,
    required this.stars,
    required this.tags,
    required this.comment,
    required this.tipEgp,
    this.reply = '',
  });

  final String bookingId;
  final int stars;
  final List<String> tags;
  final String comment;
  final int tipEgp;

  /// What the owner wrote back, empty until they answer.
  final String reply;
}
