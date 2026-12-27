import 'package:banna_app/preview_samples/preview_sample_data.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store that has been created but has nothing in it yet.
final class _EmptyStore implements StoreCatalogRepository {
  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime.now(),
    newProducts: const [],
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async => const [];
  @override
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort) async =>
      const [];
  @override
  Future<List<StoreProduct>> search(String query, StoreSort sort) async =>
      const [];
  @override
  Future<StoreProduct> product(String productId) async =>
      throw const StoreCatalogException('product_not_found', 'مش موجود');
  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async =>
      throw const StoreCatalogException('product_not_found', 'مش موجود');
  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async => const [];
  @override
  Future<StoreReview> submitReview(
    String productId, {
    required int stars,
    required String text,
  }) async => throw const StoreCatalogException('not_purchased', 'مش شاري');
}

/// A store with one product of its own.
final class _OneProductStore implements StoreCatalogRepository {
  _OneProductStore({this.reviewsFail = false});

  /// The app owns the product but its reviews call fails: the preview must
  /// show the app's own failure, not the template's «هذا المنتج غير موجود».
  final bool reviewsFail;

  static const own = StoreProduct(
    id: 'own-1',
    categoryId: 'own-cat',
    name: 'منتج العميل',
    brand: 'علامته',
    description: 'منتج العميل الحقيقي',
    price: 500,
    rating: 4.5,
    ratingCount: 3,
    soldCount: 2,
  );

  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [
      StoreCategory(
        id: 'own-cat',
        name: 'قسم العميل',
        subtitle: '',
        productCount: 1,
        iconKey: 'bag',
      ),
    ],
    flashProducts: const [],
    flashEndsAt: DateTime.now(),
    newProducts: const [own],
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async => const [own];
  @override
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort) async =>
      categoryId == 'own-cat' ? const [own] : const [];
  @override
  Future<List<StoreProduct>> search(String query, StoreSort sort) async =>
      const [];
  @override
  Future<StoreProduct> product(String productId) async => own;
  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async {
    if (reviewsFail) {
      throw const StoreCatalogException('server', 'السيرفر وقع');
    }
    return const StoreReviewSummary(
      productId: 'own-1',
      average: 0,
      count: 0,
      distribution: {},
    );
  }
  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async {
    if (reviewsFail) {
      throw const StoreCatalogException('server', 'السيرفر وقع');
    }
    return const [];
  }

  @override
  Future<StoreReview> submitReview(
    String productId, {
    required int stars,
    required String text,
  }) async => throw const StoreCatalogException('not_purchased', 'مش شاري');
}

final class _EmptyMenu implements CatalogRepository {
  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async => RestaurantMenu(
    restaurant: const Restaurant(
      id: 'rest-own',
      name: 'مطعم يوسف',
      cuisines: 'مشويات',
      rating: 4.5,
      ratingCount: 10,
      deliveryTime: 'من ٢٠ لـ ٣٠ دقيقة',
      deliveryFee: 20,
    ),
    categories: const [],
    items: const [],
  );
}

final class _NoBookings implements BookingCatalogRepository {
  static const empty = BookingHome(
    specialties: [],
    featuredSpecialists: [],
    nearbyVenues: [],
    promo: BookingPromo(title: '', subtitle: '', cta: ''),
  );

  @override
  Future<BookingHome> home() async => empty;
  @override
  Future<BookingServiceDetail> serviceDetail(String serviceId) async =>
      throw const BookingCatalogException('not_found', 'مش موجود');
  @override
  Future<BookingSpecialist> specialist(String specialistId) async =>
      throw const BookingCatalogException('not_found', 'مش موجود');
  @override
  Future<BookingVenueDetail> venueDetail(String venueId) async =>
      throw const BookingCatalogException('not_found', 'مش موجود');
}

final class _NoBranches implements BookingBranchesRepository {
  @override
  Future<List<Branch>> list() async => const [];
}

void main() {
  setUp(() => previewSampleShown.value = false);

  test('an empty store shows the sample catalog, and says so', () async {
    final repo = PreviewStoreCatalogRepository(live: _EmptyStore());
    final home = await repo.home();
    expect(home.categories, isNotEmpty);
    expect(home.newProducts, isNotEmpty);
    expect(home.storeName, 'متجر يوسف', reason: 'اسم التطبيق بيفضل اسمه');
    expect(home.banner?.imageUrl, isNotNull, reason: 'البانر صورة حقيقية');
    expect(
      home.newProducts.every((p) => (p.imageUrl ?? '').isNotEmpty),
      isTrue,
      reason: 'كل كارت موك له صورة',
    );
    expect(home.newProducts.any((p) => p.isNew), isTrue);
    // The flash row carries the offer badges, so the page is not one shape.
    expect(home.flashProducts, isNotEmpty);
    expect(previewSampleShown.value, isTrue);
  });

  test('a store with its own product is never replaced by the sample', () async {
    final repo = PreviewStoreCatalogRepository(live: _OneProductStore());
    final home = await repo.home();
    expect(home.newProducts.map((p) => p.id), ['own-1']);
    expect(home.categories.map((c) => c.id), ['own-cat']);
    expect(previewSampleShown.value, isFalse);
  });

  test('a product with no reviews yet keeps the app own empty answer', () async {
    final repo = PreviewStoreCatalogRepository(live: _OneProductStore());
    final summary = await repo.reviewSummary('own-1');
    expect(summary.count, 0);
    expect(await repo.reviews('own-1'), isEmpty);
    expect(previewSampleShown.value, isFalse);
  });

  test('a failed reviews call on the app own product is not the sample', () async {
    final repo = PreviewStoreCatalogRepository(
      live: _OneProductStore(reviewsFail: true),
    );
    await expectLater(
      repo.reviewSummary('own-1'),
      throwsA(
        isA<StoreCatalogException>().having(
          (e) => e.message,
          'message',
          'السيرفر وقع',
        ),
      ),
    );
    await expectLater(repo.reviews('own-1'), throwsA(isA<StoreCatalogException>()));
  });

  test('the sample fills a preview that has no backend at all', () async {
    final repo = PreviewStoreCatalogRepository();
    expect((await repo.home()).newProducts, isNotEmpty);
    expect((await repo.allProducts(StoreSort.newest)), isNotEmpty);
  });

  test('a product the app does not have comes from the sample', () async {
    final repo = PreviewStoreCatalogRepository(live: _EmptyStore());
    final sampleId = FakeStoreCatalogRepository.sampleProducts.first.id;
    expect((await repo.product(sampleId)).id, sampleId);
  });

  test('an empty restaurant menu keeps its own name and fills the dishes',
      () async {
    final menu =
        await PreviewCatalogRepository(live: _EmptyMenu()).menuOf('rest-own');
    expect(menu.restaurant.name, 'مطعم يوسف');
    expect(menu.items, isNotEmpty);
  });

  test('a menu the app filled is passed through', () async {
    final menu = await PreviewCatalogRepository(
      live: const FakeCatalogRepository(),
    ).menuOf(FakeCatalogRepository.sampleRestaurantId);
    expect(menu.restaurant.name, 'مطعم الشرق');
    expect(previewSampleShown.value, isFalse);
  });

  test('empty bookings show the sample home and the sample branches', () async {
    final home = await PreviewBookingCatalogRepository(live: _NoBookings())
        .home();
    expect(home.specialties, isNotEmpty);
    expect(home.nearbyVenues, isNotEmpty);
    final branches =
        await PreviewBookingBranchesRepository(live: _NoBranches()).list();
    expect(branches, isNotEmpty);
  });

  test('an owner app with no menu shows its own empty menu, not the '
      'template', () async {
    previewSampleShown.value = false;
    final repo = PreviewCatalogRepository(
      live: _EmptyMenu(),
      sampleWhenEmpty: false,
    );
    final menu = await repo.menuOf('r1');
    expect(menu.restaurant.name, 'مطعم يوسف');
    expect(menu.items, isEmpty);
    expect(menu.categories, isEmpty);
    expect(previewSampleShown.value, isFalse);
  });

  test('an owner app with no bookings never resolves the template service '
      'id', () async {
    // The template's own id reached the app's server and came back
    // SERVICE_NOT_FOUND: the preview showed a dish the owner does not sell.
    previewSampleShown.value = false;
    final repo = PreviewBookingCatalogRepository(
      live: _NoBookings(),
      sampleWhenEmpty: false,
    );
    final home = await repo.home();
    expect(home.specialties, isEmpty);
    expect(home.nearbyVenues, isEmpty);
    await expectLater(repo.serviceDetail('bsvc-haircut'), throwsA(anything));
    expect(previewSampleShown.value, isFalse);
  });

  test('a detail the live call failed to load is marked as a sample', () async {
    final repo = PreviewBookingCatalogRepository(live: _NoBookings());
    // The sample may not hold this id and throw; the mark is the point.
    Future<void> call(Future<void> Function() f) async {
      try {
        await f();
      } catch (_) {}
    }

    await call(() => repo.serviceDetail('svc-x'));
    expect(previewSampleShown.value, isTrue);
    previewSampleShown.value = false;
    await call(() => repo.specialist('sp-x'));
    expect(previewSampleShown.value, isTrue);
    previewSampleShown.value = false;
    await call(() => repo.venueDetail('vn-x'));
    expect(previewSampleShown.value, isTrue);
  });
}
