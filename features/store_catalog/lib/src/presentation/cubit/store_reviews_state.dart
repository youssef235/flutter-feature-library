part of 'store_reviews_cubit.dart';

enum StoreReviewsStatus { idle, loading, ready, failure }

/// Where a review the customer is writing has got to.
enum StoreReviewSubmitStatus { idle, sending, sent, failed }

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
    this.submitStatus = StoreReviewSubmitStatus.idle,
    this.submitMessage,
    this.submitCode,
  });

  final StoreReviewsStatus status;
  final String productId;
  final StoreReviewSummary? summary;
  final List<StoreReview> reviews;
  final StoreReviewFilter filter;

  /// The active مقاس chip, e.g. "٤٢".
  final String? sizeLabel;
  final String? errorMessage;

  final StoreReviewSubmitStatus submitStatus;

  /// What to tell the customer after a failed write: the server's own sentence
  /// for a purchase condition, ours for a bad rating.
  final String? submitMessage;

  /// The machine code behind [submitMessage] ('not_purchased',
  /// 'invalid_rating'), so the screen can word it itself.
  final String? submitCode;

  StoreReviewsState copyWith({
    StoreReviewsStatus? status,
    String? productId,
    StoreReviewSummary? summary,
    List<StoreReview>? reviews,
    StoreReviewFilter? filter,
    String? Function()? sizeLabel,
    String? Function()? errorMessage,
    StoreReviewSubmitStatus? submitStatus,
    String? Function()? submitMessage,
    String? Function()? submitCode,
  }) => StoreReviewsState(
    status: status ?? this.status,
    productId: productId ?? this.productId,
    summary: summary ?? this.summary,
    reviews: reviews ?? this.reviews,
    filter: filter ?? this.filter,
    sizeLabel: sizeLabel != null ? sizeLabel() : this.sizeLabel,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    submitStatus: submitStatus ?? this.submitStatus,
    submitMessage: submitMessage != null ? submitMessage() : this.submitMessage,
    submitCode: submitCode != null ? submitCode() : this.submitCode,
  );
}
