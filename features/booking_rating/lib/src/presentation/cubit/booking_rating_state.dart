part of 'booking_rating_cubit.dart';

enum BookingRatingStatus { idle, submitting, done, failure }

final class BookingRatingState {
  const BookingRatingState({
    this.target,
    // Zero, not five: the form used to open with all five stars filled, so a
    // customer who tapped «إرسال التقييم» without choosing anything sent five
    // stars he never picked — a false review of the shop. Nothing is chosen
    // until the customer chooses.
    this.stars = 0,
    this.tags = const {},
    this.comment = '',
    this.tipEgp = 0,
    this.status = BookingRatingStatus.idle,
    this.errorMessage,
    this.mine = const [],
  });

  final ReviewTarget? target;
  final int stars;
  final Set<String> tags;
  final String comment;
  final int tipEgp;
  final BookingRatingStatus status;
  final String? errorMessage;

  /// The reviews this customer already wrote, with the owner's reply.
  final List<BookingReview> mine;

  BookingRatingState copyWith({
    ReviewTarget? target,
    int? stars,
    Set<String>? tags,
    String? comment,
    int? tipEgp,
    BookingRatingStatus? status,
    String? Function()? errorMessage,
    List<BookingReview>? mine,
  }) => BookingRatingState(
    target: target ?? this.target,
    stars: stars ?? this.stars,
    tags: tags ?? this.tags,
    comment: comment ?? this.comment,
    tipEgp: tipEgp ?? this.tipEgp,
    status: status ?? this.status,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    mine: mine ?? this.mine,
  );
}
