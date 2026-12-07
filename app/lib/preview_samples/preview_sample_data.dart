import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:material_ui/material_ui.dart' show ValueNotifier;

/// The sample data a template preview shows where the app has none of its own
/// (owner decision, 7 Dec: "عايز موك داتا لكل المعاينات").
///
/// Preview only. These classes are imported by the builder's `main.dart`
/// alone; the exported source and the APK build from `main_generated.dart`,
/// and the export keeps only the files reachable from it, so a generated app
/// never carries this file.
///
/// The samples are the features' own offline repositories: the same entities
/// the backend seeder serves, drawn by the same screens and widgets a
/// customer's own catalog goes through. Nothing here is a preview-only
/// component, so a customer who adds the same data from the dashboard gets
/// the same screen.
///
/// The app's own data always wins: a repository that answers with content is
/// passed through untouched, and only an empty answer falls back to a sample.

/// True once a preview showed the template's sample data because the app had
/// none of its own. The preview says so above its screens, so a customer is
/// never shown sample products under the impression they are his.
final ValueNotifier<bool> previewSampleShown = ValueNotifier<bool>(false);

void _markSampleShown() => previewSampleShown.value = true;

/// The store catalog of a preview: the app's own products, or the template's
/// sample store when the app has none yet.
class PreviewStoreCatalogRepository implements StoreCatalogRepository {
  PreviewStoreCatalogRepository({this.live});

  /// The app's own catalog, null in a host with no backend.
  final StoreCatalogRepository? live;

  final FakeStoreCatalogRepository _sample = FakeStoreCatalogRepository();

  @override
  Future<StoreHome> home() async {
    final own = await live?.home();
    if (own == null) {
      _markSampleShown();
      return _sample.home();
    }
    // A store with no products at all has nothing to draw: the home would be
    // a bar over an empty page. The sample store fills it, and its categories
    // come with its products so a chip never leads to an empty listing.
    if (own.categories.isEmpty &&
        own.newProducts.isEmpty &&
        own.flashProducts.isEmpty &&
        own.featuredProducts.isEmpty) {
      final sample = await _sample.home();
      _markSampleShown();
      return StoreHome(
        storeName: own.storeName.isEmpty ? sample.storeName : own.storeName,
        categories: sample.categories,
        flashProducts: sample.flashProducts,
        flashEndsAt: sample.flashEndsAt,
        newProducts: sample.newProducts,
        featuredProducts: sample.featuredProducts,
        banner: own.banner,
      );
    }
    return own;
  }

  @override
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort) async {
    final own = await live?.products(categoryId, sort);
    if (own != null && own.isNotEmpty) return own;
    final sample = await _sample.products(categoryId, sort);
    if (sample.isNotEmpty) _markSampleShown();
    return sample;
  }

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async {
    final own = await live?.allProducts(sort);
    if (own != null && own.isNotEmpty) return own;
    _markSampleShown();
    return _sample.allProducts(sort);
  }

  @override
  Future<List<StoreProduct>> search(String query, StoreSort sort) async {
    final own = await live?.search(query, sort);
    if (own != null && own.isNotEmpty) return own;
    // An empty search on a store the app owns is the app's own answer: only
    // a store that has nothing at all searches the sample.
    final hasOwn = await _ownsAnyProduct();
    if (hasOwn) return own ?? const <StoreProduct>[];
    _markSampleShown();
    return _sample.search(query, sort);
  }

  @override
  Future<StoreProduct> product(String productId) async {
    if (live != null) {
      try {
        return await live!.product(productId);
      } catch (_) {
        // Not in the app's catalog: it is one of the sample cards.
      }
    }
    _markSampleShown();
    return _sample.product(productId);
  }

  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async {
    if (live != null) {
      try {
        return await live!.reviewSummary(productId);
      } catch (_) {
        // A sample product has no reviews in the app's own catalog.
      }
    }
    return _sample.reviewSummary(productId);
  }

  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async {
    if (live != null) {
      try {
        final own = await live!.reviews(
          productId,
          filter: filter,
          sizeLabel: sizeLabel,
        );
        if (own.isNotEmpty) return own;
      } catch (_) {
        // A sample product has no reviews in the app's own catalog.
      }
    }
    return _sample.reviews(productId, filter: filter, sizeLabel: sizeLabel);
  }

  Future<bool> _ownsAnyProduct() async {
    if (live == null) return false;
    try {
      final home = await live!.home();
      return home.newProducts.isNotEmpty ||
          home.flashProducts.isNotEmpty ||
          home.featuredProducts.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}

/// The restaurant menu of a preview: the app's own menu, or the template's
/// sample restaurant when the app's menu is empty.
class PreviewCatalogRepository implements CatalogRepository {
  PreviewCatalogRepository({this.live});

  /// The app's own menu, null in a host with no backend.
  final CatalogRepository? live;

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async {
    RestaurantMenu? own;
    if (live != null) {
      try {
        own = await live!.menuOf(restaurantId);
      } catch (_) {
        own = null;
      }
    }
    if (own == null) {
      _markSampleShown();
      return FakeCatalogRepository.menu;
    }
    if (own.items.isNotEmpty) return own;
    // The app's restaurant exists but has no dishes yet: keep its own name,
    // rating and delivery line, and fill the menu from the sample.
    _markSampleShown();
    return RestaurantMenu(
      restaurant: own.restaurant,
      categories: FakeCatalogRepository.menu.categories,
      items: FakeCatalogRepository.menu.items,
    );
  }
}

/// The bookings catalog of a preview: the app's own services, or the
/// template's sample bookings home when the app has none.
class PreviewBookingCatalogRepository implements BookingCatalogRepository {
  PreviewBookingCatalogRepository({this.live});

  /// The app's own catalog, null in a host with no backend.
  final BookingCatalogRepository? live;

  final FakeBookingCatalogRepository _sample = FakeBookingCatalogRepository();

  @override
  Future<BookingHome> home() async {
    final own = await live?.home();
    if (own == null) {
      _markSampleShown();
      return _sample.home();
    }
    if (own.specialties.isEmpty &&
        own.featuredSpecialists.isEmpty &&
        own.nearbyVenues.isEmpty) {
      _markSampleShown();
      return _sample.home();
    }
    return own;
  }

  @override
  Future<BookingServiceDetail> serviceDetail(String serviceId) async {
    if (live != null) {
      try {
        return await live!.serviceDetail(serviceId);
      } catch (_) {
        // Not one of the app's services: it is a sample card.
      }
    }
    return _sample.serviceDetail(serviceId);
  }

  @override
  Future<BookingSpecialist> specialist(String specialistId) async {
    if (live != null) {
      try {
        return await live!.specialist(specialistId);
      } catch (_) {
        // Not one of the app's specialists: it is a sample card.
      }
    }
    return _sample.specialist(specialistId);
  }

  @override
  Future<BookingVenueDetail> venueDetail(String venueId) async {
    if (live != null) {
      try {
        return await live!.venueDetail(venueId);
      } catch (_) {
        // Not one of the app's venues: it is a sample card.
      }
    }
    return _sample.venueDetail(venueId);
  }
}

/// The branches of a preview: the app's own branches, or the template's
/// sample branches when the app has none.
class PreviewBookingBranchesRepository implements BookingBranchesRepository {
  PreviewBookingBranchesRepository({this.live});

  /// The app's own branches, null in a host with no backend.
  final BookingBranchesRepository? live;

  final FakeBookingBranchesRepository _sample =
      FakeBookingBranchesRepository();

  @override
  Future<List<Branch>> list() async {
    final own = await live?.list();
    if (own != null && own.isNotEmpty) return own;
    _markSampleShown();
    return _sample.list();
  }
}

/// The repository a preview reads: the app's own when the host has a client,
/// else the feature's own offline repository. In a preview it is always the
/// sample-aware wrapper, so an app with no data of its own still shows a full
/// screen; outside a preview nothing changes.
T? previewRepository<T>({
  required bool preview,
  required T? live,
  required T Function(T? live) sample,
}) => preview ? sample(live) : live;
