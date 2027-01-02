import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/order_rating.dart';
import '../../domain/repositories/ratings_repository.dart';
import '../../rating_events.dart';
import 'rating_state.dart';
import '../../rating_strings.dart';

/// The rating form: the host starts it with [startRating] for a
/// delivered order, the user rates food and courier, and [submit]
/// persists and emits [OrderRated] for the host.
final class RatingCubit extends Cubit<RatingState> {
  RatingCubit({
    required RatingsRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const RatingState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(RatingsException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = RatingStrings.forAppLanguage;
    return switch (e.code) {
      'already_rated' => s.alreadyRated,
      _ => e.message,
    };
  }


  final RatingsRepository _repository;
  final EventBus _eventBus;

  /// Test-only handle on the repository.
  RatingsRepository get test_repository => _repository;
  String? _userId;

  /// Remembers the signed-in user (hosts call this on sign-in).
  void loadFor(String userId) {
    _userId = userId;
    emit(const RatingState());
  }

  /// Incoming contract: opens the form for one delivered order.
  void startRating(RatingContext context) {
    emit(RatingState(status: RatingStatus.editing, context: context));
  }

  /// Backend truth: has this order been rated already? Null user (not
  /// signed in yet) or a failed read answers "not rated", which keeps the
  /// action visible rather than silently swallowing a rating.
  Future<bool> isRated(int orderId) async {
    final userId = _userId;
    if (userId == null) return false;
    final rating = await _repository.ratingOf(userId, orderId);
    return rating != null;
  }

  void setFoodRating(int stars) {
    if (stars < 1 || stars > 5) return;
    emit(state.copyWith(foodRating: stars));
  }

  void toggleTag(String tag) {
    if (!OrderRating.allowedTags.contains(tag)) return;
    final tags = Set<String>.of(state.tags);
    tags.contains(tag) ? tags.remove(tag) : tags.add(tag);
    emit(state.copyWith(tags: tags));
  }

  void setNote(String note) {
    emit(state.copyWith(note: note));
  }

  void setCourierRating(int stars) {
    if (stars < 1 || stars > 5) return;
    emit(state.copyWith(courierRating: stars));
  }

  void setTip(double amount) {
    if (amount < 0) return;
    // Tapping the selected preset again clears the tip.
    emit(state.copyWith(tipAmount: state.tipAmount == amount ? 0 : amount));
  }

  /// Submits; on success [OrderRated] goes out for the host.
  Future<void> submit() async {
    final userId = _userId;
    final context = state.context;
    if (userId == null || context == null || !state.canSubmit) return;
    emit(state.copyWith(status: RatingStatus.submitting));
    try {
      await _repository.submit(
        userId,
        OrderRating(
          orderId: context.orderId,
          foodRating: state.foodRating,
          tags: OrderRating.allowedTags
              .where(state.tags.contains)
              .toList(growable: false),
          note: state.note.isEmpty ? null : state.note,
          courierRating: state.courierRating,
          tipAmount: state.tipAmount,
        ),
      );
      emit(state.copyWith(status: RatingStatus.submitted));
      _eventBus.emit(OrderRated(orderId: context.orderId));
    } on RatingsException catch (e) {
      emit(
        state.copyWith(status: RatingStatus.failure, errorMessage: _failure(e)),
      );
    }
  }
}
