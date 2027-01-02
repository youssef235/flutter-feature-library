import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../booking_rating_events.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/booking_rating_repository.dart';
import '../../booking_rating_strings.dart';

part 'booking_rating_state.dart';

/// Coordinates the review screen (design b10). Pure UI + events.
final class BookingRatingCubit extends Cubit<BookingRatingState> {
  BookingRatingCubit({
    required BookingRatingRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const BookingRatingState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(BookingRatingException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = BookingRatingStrings.forAppLanguage;
    return switch (e.code) {
      'ALREADY_REVIEWED' => s.alreadyReviewed,
      _ => e.message,
    };
  }


  final BookingRatingRepository _repository;
  final EventBus _eventBus;

  void startReview(ReviewTarget target) =>
      emit(BookingRatingState(target: target));

  /// Loads the reviews this customer already wrote. A failed load leaves the
  /// form in place: the customer can still rate.
  Future<void> loadMine(String userId) async {
    try {
      final reviews = await _repository.mine(userId);
      emit(state.copyWith(mine: reviews));
    } on BookingRatingException catch (_) {
      // Keep whatever we had; nothing on screen claims a review exists.
    }
  }

  void setStars(int stars) => emit(state.copyWith(stars: stars.clamp(1, 5)));

  void toggleTag(String tag) {
    final next = {...state.tags};
    if (!next.remove(tag)) next.add(tag);
    emit(state.copyWith(tags: next));
  }

  void setComment(String comment) => emit(state.copyWith(comment: comment));

  void setTip(int egp) => emit(state.copyWith(tipEgp: egp));

  /// Leaves the screen without rating. The host hears it and decides where
  /// the customer goes; an empty booking id means there was no target at all
  /// (the screen was opened on its own).
  void closeScreen() => _eventBus.emit(
    BookingReviewSkipped(bookingId: state.target?.bookingId ?? ''),
  );

  void skip() {
    final t = state.target;
    if (t != null) _eventBus.emit(BookingReviewSkipped(bookingId: t.bookingId));
  }

  Future<void> submit(String userId) async {
    final t = state.target;
    if (t == null || state.status == BookingRatingStatus.submitting) return;
    // No stars chosen: say so instead of sending a rating the customer never
    // picked. The form opens at zero and only he can set it.
    if (state.stars < 1) {
      emit(
        state.copyWith(
          status: BookingRatingStatus.idle,
          errorMessage: () => BookingRatingStrings.forAppLanguage.starsRequired,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: BookingRatingStatus.submitting,
        errorMessage: () => null,
      ),
    );
    try {
      final saved = await _repository.submit(
        userId,
        BookingReview(
          bookingId: t.bookingId,
          stars: state.stars,
          tags: reviewTags.where(state.tags.contains).toList(),
          comment: state.comment.trim(),
          tipEgp: state.tipEgp,
        ),
      );
      emit(state.copyWith(status: BookingRatingStatus.done));
      _eventBus.emit(
        BookingReviewSubmitted(
          bookingId: saved.bookingId,
          stars: saved.stars,
          tipEgp: saved.tipEgp,
        ),
      );
    } on BookingRatingException catch (e) {
      emit(
        state.copyWith(
          status: BookingRatingStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }
}
