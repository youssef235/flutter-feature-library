import '../../domain/entities/order_rating.dart';

enum RatingStatus { initial, editing, submitting, submitted, failure }

/// Everything the rating screen renders: the order being rated plus the
/// in-progress form. All validation lives in the cubit (rule 12).
final class RatingState {
  const RatingState({
    this.status = RatingStatus.initial,
    this.context,
    this.foodRating = 0,
    this.tags = const {},
    this.note = '',
    this.courierRating = 0,
    this.tipAmount = 0,
    this.errorMessage,
  });

  final RatingStatus status;

  /// The order being rated; null before [RatingCubit.startRating].
  final RatingContext? context;

  final int foodRating;
  final Set<String> tags;
  final String note;
  final int courierRating;
  final double tipAmount;
  final String? errorMessage;

  bool get canSubmit =>
      foodRating >= 1 && (context?.courierName == null || courierRating >= 1);

  RatingState copyWith({
    RatingStatus? status,
    RatingContext? context,
    int? foodRating,
    Set<String>? tags,
    String? note,
    int? courierRating,
    double? tipAmount,
    String? errorMessage,
  }) =>
      RatingState(
        status: status ?? this.status,
        context: context ?? this.context,
        foodRating: foodRating ?? this.foodRating,
        tags: tags ?? this.tags,
        note: note ?? this.note,
        courierRating: courierRating ?? this.courierRating,
        tipAmount: tipAmount ?? this.tipAmount,
        errorMessage: errorMessage,
      );
}
