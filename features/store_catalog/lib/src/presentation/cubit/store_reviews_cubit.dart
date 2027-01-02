import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_review.dart';
import '../../domain/repositories/store_catalog_repository.dart';
import '../../store_catalog_events.dart';
import '../../store_catalog_strings.dart';

part 'store_reviews_state.dart';

/// Coordinates the s13 reviews screen: the overview block, the filter
/// tabs (الأحدث / الأعلى تقييم / بالصور) and the مقاس chip. Pure UI +
/// events (rule 12): اكتب تقييمك goes out as StoreReviewWriteRequested.
final class StoreReviewsCubit extends Cubit<StoreReviewsState> {
  StoreReviewsCubit({
    required StoreCatalogRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreReviewsState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(StoreCatalogException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = StoreCatalogStrings.forAppLanguage;
    return switch (e.code) {
      final code when code.endsWith('not_found') => s.notFound,
      _ => e.message,
    };
  }


  final StoreCatalogRepository _repository;
  final EventBus _eventBus;

  /// True only when the host has a composer listening for
  /// [StoreReviewWriteRequested]. The screen hides اكتب تقييمك otherwise: a
  /// button that emits an event nobody hears is a dead button.
  bool canWriteReview = false;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: loads the overview + newest reviews.
  Future<void> loadFor(String productId) async {
    _retryLoad = () => loadFor(productId);
    emit(
      state.copyWith(status: StoreReviewsStatus.loading, productId: productId),
    );
    try {
      final summary = await _repository.reviewSummary(productId);
      final reviews = await _repository.reviews(
        productId,
        filter: state.filter.wire,
        sizeLabel: state.sizeLabel,
      );
      emit(
        state.copyWith(
          status: StoreReviewsStatus.ready,
          summary: summary,
          reviews: reviews,
        ),
      );
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          status: StoreReviewsStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// The s13 tabs.
  Future<void> selectFilter(StoreReviewFilter filter) async {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    await _reload();
  }

  /// The مقاس chip: taps toggle the size filter on/off.
  Future<void> toggleSize(String sizeLabel) async {
    final next = state.sizeLabel == sizeLabel ? null : sizeLabel;
    emit(state.copyWith(sizeLabel: () => next));
    await _reload();
  }

  Future<void> _reload() async {
    if (state.productId.isEmpty) return;
    try {
      final reviews = await _repository.reviews(
        state.productId,
        filter: state.filter.wire,
        sizeLabel: state.sizeLabel,
      );
      emit(state.copyWith(reviews: reviews));
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          status: StoreReviewsStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// The اكتب تقييمك tap.
  /// Clears the last attempt, so a composer opened after a failure starts
  /// clean instead of showing the previous error before anything was sent.
  void resetSubmit() {
    if (state.submitStatus == StoreReviewSubmitStatus.idle) return;
    emit(
      state.copyWith(
        submitStatus: StoreReviewSubmitStatus.idle,
        submitMessage: () => null,
        submitCode: () => null,
      ),
    );
  }

  /// Writes one review and, when it lands, reloads the cards and the summary
  /// so the number the customer sees is the server's new number.
  Future<bool> submitReview({required int stars, required String text}) async {
    final productId = state.productId;
    if (productId.isEmpty) return false;
    emit(
      state.copyWith(
        submitStatus: StoreReviewSubmitStatus.sending,
        submitMessage: () => null,
        submitCode: () => null,
      ),
    );
    try {
      await _repository.submitReview(productId, stars: stars, text: text);
      await loadFor(productId);
      emit(state.copyWith(submitStatus: StoreReviewSubmitStatus.sent));
      return true;
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          submitStatus: StoreReviewSubmitStatus.failed,
          submitMessage: () => _failure(e),
          submitCode: () => e.code,
        ),
      );
      return false;
    }
  }

  void writeReview() {
    _eventBus.emit(StoreReviewWriteRequested(productId: state.productId));
  }
}
