import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late StoreReviewsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreReviewsCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the overview and the design cards load', () async {
    await cubit.loadFor('sp-air-runner');
    expect(cubit.state.status, StoreReviewsStatus.ready);
    final summary = cubit.state.summary!;
    expect(summary.average, 4.7);
    expect(summary.count, 3);
    expect(summary.distribution[5], closeTo(2 / 3, 0.001));
    expect(cubit.state.reviews, hasLength(3));
    // الأحدث: newest first.
    expect(cubit.state.reviews.first.id, 'sr-3');
  });

  test('the top tab sorts by stars and the size chip filters', () async {
    await cubit.loadFor('sp-air-runner');
    await cubit.selectFilter(StoreReviewFilter.top);
    expect(cubit.state.reviews.last.stars, 4);
    await cubit.toggleSize('٤١');
    expect(cubit.state.reviews, hasLength(1));
    expect(cubit.state.reviews.single.id, 'sr-2');
    await cubit.toggleSize('٤١'); // toggle off
    expect(cubit.state.reviews, hasLength(3));
  });

  test('the photos tab keeps only photo reviews', () async {
    await cubit.loadFor('sp-air-runner');
    await cubit.selectFilter(StoreReviewFilter.withPhotos);
    expect(cubit.state.reviews, hasLength(1));
    expect(cubit.state.reviews.single.id, 'sr-1');
  });

  test('writeReview emits StoreReviewWriteRequested', () async {
    await cubit.loadFor('sp-air-runner');
    final requested = expectLater(
      eventBus.on<StoreReviewWriteRequested>(),
      emits(isA<StoreReviewWriteRequested>()),
    );
    cubit.writeReview();
    await requested;
  });

  test('an unknown product surfaces a failure', () async {
    await cubit.loadFor('nope');
    expect(cubit.state.status, StoreReviewsStatus.failure);
    expect(cubit.state.errorMessage, isNotEmpty);
  });

  test('a composer opened after a failure starts clean', () async {
    final c = StoreReviewsCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: EventBus(),
    );
    await c.loadFor('sp-air-runner');
    // A rating outside 1..5 is what the server refuses with 400.
    await c.submitReview(stars: 0, text: '');
    expect(c.state.submitStatus, StoreReviewSubmitStatus.failed);
    c.resetSubmit();
    expect(c.state.submitStatus, StoreReviewSubmitStatus.idle);
    expect(c.state.submitMessage, isNull);
  });
}
