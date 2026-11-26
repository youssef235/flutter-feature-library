part of 'booking_rating_cubit.dart';

enum BookingRatingStatus { idle, submitting, done, failure }

final class BookingRatingState {
  const BookingRatingState({
    this.target,
    this.stars = 5,
    this.tags = const {},
    this.comment = '',
    this.tipEgp = 0,
    this.status = BookingRatingStatus.idle,
    this.errorMessage,
  });

  final ReviewTarget? target;
  final int stars;
  final Set<String> tags;
  final String comment;
  final int tipEgp;
  final BookingRatingStatus status;
  final String? errorMessage;

  BookingRatingState copyWith({
    ReviewTarget? target,
    int? stars,
    Set<String>? tags,
    String? comment,
    int? tipEgp,
    BookingRatingStatus? status,
    String? Function()? errorMessage,
  }) =>
      BookingRatingState(
        target: target ?? this.target,
        stars: stars ?? this.stars,
        tags: tags ?? this.tags,
        comment: comment ?? this.comment,
        tipEgp: tipEgp ?? this.tipEgp,
        status: status ?? this.status,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
