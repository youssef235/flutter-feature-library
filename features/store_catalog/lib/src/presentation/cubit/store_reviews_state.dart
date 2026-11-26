part of 'store_reviews_cubit.dart';

enum StoreReviewsStatus { idle, loading, ready, failure }

/// State for the s13 reviews screen.
final class StoreReviewsState {
  const StoreReviewsState({
    this.status = StoreReviewsStatus.idle,
    this.productId = '',
    this.summary,
    this.reviews = const [],
    this.filter = StoreReviewFilter.newest,
    this.sizeLabel,
    this.errorMessage,
  });

  final StoreReviewsStatus status;
  final String productId;
  final StoreReviewSummary? summary;
  final List<StoreReview> reviews;
  final StoreReviewFilter filter;

  /// The active مقاس chip, e.g. "٤٢".
  final String? sizeLabel;
  final String? errorMessage;

  StoreReviewsState copyWith({
    StoreReviewsStatus? status,
    String? productId,
    StoreReviewSummary? summary,
    List<StoreReview>? reviews,
    StoreReviewFilter? filter,
    String? Function()? sizeLabel,
    String? Function()? errorMessage,
  }) =>
      StoreReviewsState(
        status: status ?? this.status,
        productId: productId ?? this.productId,
        summary: summary ?? this.summary,
        reviews: reviews ?? this.reviews,
        filter: filter ?? this.filter,
        sizeLabel: sizeLabel != null ? sizeLabel() : this.sizeLabel,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
