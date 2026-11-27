import 'package:app_core/app_core.dart';

/// Emitted when the review was saved (design b10).
final class BookingReviewSubmitted extends AppEvent {
  const BookingReviewSubmitted({
    required this.bookingId,
    required this.stars,
    required this.tipEgp,
  });

  final String bookingId;
  final int stars;
  final int tipEgp;
}

/// Emitted when the user taps تخطي دلوقتي.
final class BookingReviewSkipped extends AppEvent {
  const BookingReviewSkipped({required this.bookingId});

  final String bookingId;
}
