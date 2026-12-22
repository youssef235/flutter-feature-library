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

/// The template store's own art and badges: the photos, the banner and the
/// new/offer flags the backend seeder serves for `tpl-store`. An empty app's
/// preview shows the same store a filled one does, instead of grey
/// placeholders — a card with no photo is what made the preview look empty.
const _sampleBanner = StoreBanner(
  imageUrl:
      'https://images.unsplash.com/photo-1483985988355-763728e1935b'
      '?w=1200&q=80&auto=format&fit=crop',
  title: 'تخفيضات نهاية الموسم',
  subtitle: 'خصومات على تشكيلة الشتا',
  ctaLabel: 'تسوّق دلوقتي',
);

/// Per product: its photo, whether it is new, and a plainer name and brand
/// than the seed's transliterations.
const _sampleLook = <String, ({String imageUrl, bool isNew, String? name, String? brand})>{
  'sp-cloud-walk': (
    imageUrl: 'https://images.unsplash.com/photo-1460353581641-37baddab0fa2?auto=format&fit=crop&w=800&q=80',
    isNew: true,
    name: 'حذاء رياضي كلود ووك',
    brand: 'سبورت لاين',
  ),
  'sp-air-runner': (
    imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: 'حذاء رياضي إير رانر',
    brand: 'سبورت لاين',
  ),
  'sp-classic-leather': (
    imageUrl: 'https://images.unsplash.com/photo-1533867617858-e7b97e060509?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: null,
    brand: null,
  ),
  'sp-luna-watch': (
    imageUrl: 'https://images.unsplash.com/photo-1523170335258-f5ed11844a49?auto=format&fit=crop&w=800&q=80',
    isNew: true,
    name: null,
    brand: null,
  ),
  'sp-pro-light-buds': (
    imageUrl: 'https://images.unsplash.com/photo-1583394838336-acd977736f90?auto=format&fit=crop&w=800&q=80',
    isNew: true,
    name: null,
    brand: null,
  ),
  'sp-smart-watch': (
    imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: null,
    brand: null,
  ),
  'sp-red-handbag': (
    imageUrl: 'https://images.unsplash.com/photo-1584917865442-de89df76afd3?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: null,
    brand: null,
  ),
  'sp-chic-crossbag': (
    imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: null,
    brand: null,
  ),
  'sp-phone-ultra': (
    imageUrl: 'https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?auto=format&fit=crop&w=800&q=80',
    isNew: true,
    name: null,
    brand: null,
  ),
  'sp-oversize-tee': (
    imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: null,
    brand: null,
  ),
  'sp-denim-jeans': (
    imageUrl: 'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=800&q=80',
    isNew: false,
    name: null,
    brand: null,
  ),
};

/// One sample card with the template's photo and badge. A card the seed has
/// no look for keeps its own icon.
StoreProduct _dressed(StoreProduct p) {
  final look = _sampleLook[p.id];
  if (look == null) return p;
  return StoreProduct(
    id: p.id,
    categoryId: p.categoryId,
    name: look.name ?? p.name,
    brand: look.brand ?? p.brand,
    description: p.description,
    price: p.price,
    oldPrice: p.oldPrice,
    discountPercent: p.discountPercent,
    rating: p.rating,
    ratingCount: p.ratingCount,
    soldCount: p.soldCount,
    isNew: look.isNew,
    sizes: p.sizes,
    colors: p.colors,
    iconKey: p.iconKey,
    imageUrl: look.imageUrl,
  );
}

List<StoreProduct> _dressedAll(List<StoreProduct> items) =>
    [for (final p in items) _dressed(p)];

/// A product of the template's own catalogue with the template's photo on it
/// when the catalogue came back without one. The seeded template carries no
/// image urls, so the preview drew a grey card with a broken-image mark for
/// every product — the empty, ugly preview the owner asked to fix (29 Nov).
/// Only the template preview fills them: the photos belong to the template's
/// own demo products, never to an owner's app, where a photo he did not
/// upload is a product he does not sell.
StoreProduct _withArt(StoreProduct p) {
  final own = p.imageUrl;
  if (own != null && own.isNotEmpty) return p;
  final look = _sampleLook[p.id];
  if (look == null) return p;
  return StoreProduct(
    id: p.id,
    categoryId: p.categoryId,
    name: p.name,
    brand: p.brand,
    description: p.description,
    price: p.price,
    oldPrice: p.oldPrice,
    discountPercent: p.discountPercent,
    rating: p.rating,
    ratingCount: p.ratingCount,
    soldCount: p.soldCount,
    isNew: p.isNew,
    sizes: p.sizes,
    colors: p.colors,
    iconKey: p.iconKey,
    imageUrl: look.imageUrl,
  );
}

List<StoreProduct> _withArtAll(List<StoreProduct> items) =>
    [for (final p in items) _withArt(p)];

// The template's own demo photos for the restaurant menu, the bookings home
// and its specialists. They ship inside the app as assets
// (`assets/placeholders/`), so the template preview shows the dishes, the
// specialties and the venues it names instead of a glyph on a grey card. Only
// the template preview uses them: an owner's app shows what its dashboard
// holds, and a photo he did not set is a dish he does not sell.
const _dishPhoto = <String, String>{
  'item-classic-burger': 'asset:assets/placeholders/menu-classic-burger.png',
  'item-double-cheese': 'asset:assets/placeholders/menu-double-cheese.png',
  'item-shawarma-arabi': 'asset:assets/placeholders/menu-shawarma.png',
  'item-cheese-fries': 'asset:assets/placeholders/menu-cheese-fries.png',
  'item-lotus-shake': 'asset:assets/placeholders/menu-lotus-shake.png',
};

const _specialtyPhoto = <String, String>{
  'bspec-barber': 'asset:assets/placeholders/spec-barber.png',
  'bspec-dental': 'asset:assets/placeholders/spec-dental.png',
  'bspec-spa': 'asset:assets/placeholders/spec-spa.png',
  'bspec-training': 'asset:assets/placeholders/spec-training.png',
};

const _specialistPhoto = <String, String>{
  'bsp-karem': 'asset:assets/placeholders/spec-barber.png',
  'bsp-mariam': 'asset:assets/placeholders/spec-dental.png',
  'bsp-saif': 'asset:assets/placeholders/spec-training.png',
};

const _venuePhoto = <String, String>{
  'bvn-elegance': 'asset:assets/placeholders/venue-salon.png',
  'bvn-smilecare': 'asset:assets/placeholders/venue-clinic.png',
};

const _promoPhoto = 'asset:assets/placeholders/promo-first-booking.png';

MenuItem _dishPhotoOf(MenuItem i) {
  final own = i.imageUrl;
  if (own != null && own.isNotEmpty) return i;
  final photo = _dishPhoto[i.id];
  if (photo == null) return i;
  return MenuItem(
    id: i.id,
    categoryId: i.categoryId,
    name: i.name,
    description: i.description,
    price: i.price,
    originalPrice: i.originalPrice,
    badge: i.badge,
    rating: i.rating,
    ratingCount: i.ratingCount,
    calories: i.calories,
    sizes: i.sizes,
    extras: i.extras,
    iconKey: i.iconKey,
    imageUrl: photo,
    isNew: i.isNew,
  );
}

RestaurantMenu _menuPhotos(RestaurantMenu m) => RestaurantMenu(
  restaurant: m.restaurant,
  categories: m.categories,
  items: [for (final i in m.items) _dishPhotoOf(i)],
);

BookingHome _homePhotos(BookingHome h) => BookingHome(
  specialties: [
    for (final s in h.specialties)
      (s.imageUrl ?? '').isNotEmpty || _specialtyPhoto[s.id] == null
          ? s
          : BookingSpecialty(
              id: s.id,
              name: s.name,
              iconKey: s.iconKey,
              imageUrl: _specialtyPhoto[s.id],
            ),
  ],
  featuredSpecialists: [
    for (final s in h.featuredSpecialists)
      (s.imageUrl ?? '').isNotEmpty || _specialistPhoto[s.id] == null
          ? s
          : SpecialistCard(
              id: s.id,
              name: s.name,
              title: s.title,
              venueName: s.venueName,
              rating: s.rating,
              imageUrl: _specialistPhoto[s.id],
            ),
  ],
  nearbyVenues: [
    for (final v in h.nearbyVenues)
      (v.imageUrl ?? '').isNotEmpty || _venuePhoto[v.id] == null
          ? v
          : BookingVenue(
              id: v.id,
              name: v.name,
              tags: v.tags,
              distanceKm: v.distanceKm,
              priceFrom: v.priceFrom,
              nextSlotLabel: v.nextSlotLabel,
              iconKey: v.iconKey,
              imageUrl: _venuePhoto[v.id],
            ),
  ],
  promo: (h.promo.imageUrl ?? '').isNotEmpty
      ? h.promo
      : BookingPromo(
          title: h.promo.title,
          subtitle: h.promo.subtitle,
          cta: h.promo.cta,
          imageUrl: _promoPhoto,
        ),
);

/// True once a preview showed the template's sample data because the app had
/// none of its own. The preview says so above its screens, so a customer is
/// never shown sample products under the impression they are his.
final ValueNotifier<bool> previewSampleShown = ValueNotifier<bool>(false);

void _markSampleShown() => previewSampleShown.value = true;

/// The store catalog of a preview: the app's own products, or the template's
/// sample store when the app has none yet.
class PreviewStoreCatalogRepository implements StoreCatalogRepository {
  PreviewStoreCatalogRepository({this.live, this.sampleWhenEmpty = true,
      this.storeSample = true});

  /// The app's own catalog, null in a host with no backend.
  final StoreCatalogRepository? live;

  /// Whether an app with nothing of its own falls back to the template's
  /// sample store. True for the template gallery, which has no app and no
  /// data to show. False for a preview of the owner's OWN app: an empty app
  /// must say it is empty, not wear the template's catalogue under its name.
  final bool sampleWhenEmpty;

  /// Whether this preview is the store template itself. The sample banner and
  /// the sample photos are the store's own marketing («تخفيضات نهاية
  /// الموسم»); another store-type template (the pharmacy) must not inherit
  /// them, so it shows its own banner or none at all.
  final bool storeSample;

  final FakeStoreCatalogRepository _sample = FakeStoreCatalogRepository();

  @override
  Future<StoreHome> home() async {
    final own = await live?.home();
    if (own == null) {
      if (!sampleWhenEmpty) return _emptyHome('');
      _markSampleShown();
      final sample = await _sample.home();
      return StoreHome(
        storeName: sample.storeName,
        categories: sample.categories,
        flashProducts: _dressedAll(sample.flashProducts),
        flashEndsAt: sample.flashEndsAt,
        newProducts: _dressedAll(sample.newProducts),
        featuredProducts: _dressedAll(sample.featuredProducts),
        banner: storeSample ? _sampleBanner : null,
      );
    }
    // A store with no products at all has nothing to draw: the home would be
    // a bar over an empty page. The sample store fills it, and its categories
    // come with its products so a chip never leads to an empty listing.
    if (own.categories.isEmpty &&
        own.newProducts.isEmpty &&
        own.flashProducts.isEmpty &&
        own.featuredProducts.isEmpty) {
      if (!sampleWhenEmpty) return own;
      final sample = await _sample.home();
      _markSampleShown();
      return StoreHome(
        storeName: own.storeName.isEmpty ? sample.storeName : own.storeName,
        categories: sample.categories,
        flashProducts: _dressedAll(sample.flashProducts),
        flashEndsAt: sample.flashEndsAt,
        newProducts: _dressedAll(sample.newProducts),
        featuredProducts: _dressedAll(sample.featuredProducts),
        banner: own.banner ?? (storeSample ? _sampleBanner : null),
      );
    }
    // The template's own catalogue, drawn with the template's photos and
    // banner where the seed left them empty. An owner's own app is returned
    // exactly as he saved it.
    if (!sampleWhenEmpty) return own;
    return StoreHome(
      storeName: own.storeName,
      categories: own.categories,
      flashProducts: _withArtAll(own.flashProducts),
      flashEndsAt: own.flashEndsAt,
      newProducts: _withArtAll(own.newProducts),
      featuredProducts: _withArtAll(own.featuredProducts),
      banner: own.banner ?? (storeSample ? _sampleBanner : null),
    );
  }

  @override
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort) async {
    final own = await live?.products(categoryId, sort);
    if (own != null && own.isNotEmpty) {
      return sampleWhenEmpty ? _withArtAll(own) : own;
    }
    if (!sampleWhenEmpty) return own ?? const <StoreProduct>[];
    final sample = await _sample.products(categoryId, sort);
    if (sample.isNotEmpty) _markSampleShown();
    return _dressedAll(sample);
  }

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async {
    final own = await live?.allProducts(sort);
    if (own != null && own.isNotEmpty) {
      return sampleWhenEmpty ? _withArtAll(own) : own;
    }
    if (!sampleWhenEmpty) return own ?? const <StoreProduct>[];
    _markSampleShown();
    return _dressedAll(await _sample.allProducts(sort));
  }

  @override
  Future<List<StoreProduct>> search(String query, StoreSort sort) async {
    final own = await live?.search(query, sort);
    if (own != null && own.isNotEmpty) {
      return sampleWhenEmpty ? _withArtAll(own) : own;
    }
    // An empty search on a store the app owns is the app's own answer: only
    // a store that has nothing at all searches the sample.
    final hasOwn = await _ownsAnyProduct();
    if (hasOwn) return own ?? const <StoreProduct>[];
    if (!sampleWhenEmpty) return own ?? const <StoreProduct>[];
    _markSampleShown();
    return _dressedAll(await _sample.search(query, sort));
  }

  /// The honest empty answer: the app's own name and nothing else, so the
  /// store screens draw their own empty state instead of the template's.
  StoreHome _emptyHome(String storeName) => StoreHome(
    storeName: storeName,
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime.now(),
    newProducts: const [],
  );

  @override
  Future<StoreProduct> product(String productId) async {
    if (live != null) {
      try {
        final own = await live!.product(productId);
        return sampleWhenEmpty ? _withArt(own) : own;
      } catch (_) {
        // A preview of the owner's own app reports a product it does not
        // sell instead of drawing the template's.
        if (!sampleWhenEmpty) rethrow;
        // Not in the app's catalog: it is one of the sample cards.
      }
    }
    if (!sampleWhenEmpty) throw StateError('preview has no product');
    _markSampleShown();
    return _dressed(await _sample.product(productId));
  }

  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async {
    if (live != null) {
      try {
        // A 200 with no reviews is the app's own answer: the screen draws its
        // own empty state instead of the template's samples.
        return await live!.reviewSummary(productId);
      } catch (_) {
        if (!sampleWhenEmpty) rethrow;
        // The app sells this product, so the failure is the app's own and the
        // screen must say it; only a product the app does not have is a
        // sample card.
        if (await _ownsProduct(productId)) rethrow;
        _markSampleShown();
      }
    }
    return _sample.reviewSummary(productId);
  }

  @override
  Future<StoreReview> submitReview(
    String productId, {
    required int stars,
    required String text,
  }) {
    // A preview must never pretend a review was written: the write goes to the
    // app's own backend or it fails loudly.
    final backend = live;
    if (backend == null) {
      throw const StoreCatalogException(
        'preview_only',
        'المعاينة مش بتكتب مراجعات من غير سيرفر',
      );
    }
    return backend.submitReview(productId, stars: stars, text: text);
  }

  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async {
    if (live != null) {
      try {
        // Empty is an answer, not a reason to show the samples: a product with
        // no reviews yet used to land on the sample store's «مش موجود».
        return await live!.reviews(
          productId,
          filter: filter,
          sizeLabel: sizeLabel,
        );
      } catch (_) {
        if (!sampleWhenEmpty) rethrow;
        if (await _ownsProduct(productId)) rethrow;
        _markSampleShown();
      }
    }
    return _sample.reviews(productId, filter: filter, sizeLabel: sizeLabel);
  }

  /// True when the app's own catalog sells this product. Its reviews then
  /// belong to the app, and a failed call must not turn into the template's
  /// «المنتج ده مش موجود».
  Future<bool> _ownsProduct(String productId) async {
    try {
      await live!.product(productId);
      return true;
    } catch (_) {
      return false;
    }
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
  PreviewCatalogRepository({this.live, this.sampleWhenEmpty = true});

  /// The app's own menu, null in a host with no backend.
  final CatalogRepository? live;

  /// Whether an app with nothing of its own wears the template's sample
  /// restaurant. True for the template gallery; false for a preview of the
  /// owner's OWN app, where a sample dish is a dish the customer does not sell.
  final bool sampleWhenEmpty;

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async {
    RestaurantMenu? own;
    if (live != null) {
      try {
        own = await live!.menuOf(restaurantId);
      } catch (_) {
        // A preview of the owner's own app reports the failure instead of
        // answering with the template's menu.
        if (!sampleWhenEmpty) rethrow;
        own = null;
      }
    }
    if (!sampleWhenEmpty) {
      if (own != null) return own;
      throw StateError('preview has no catalog');
    }
    if (own == null) {
      _markSampleShown();
      return _menuPhotos(FakeCatalogRepository.menu);
    }
    if (own.items.isNotEmpty) {
      return _menuPhotos(own);
    }
    // The app's restaurant exists but has no dishes yet: keep its own name,
    // rating and delivery line, and fill the menu from the sample.
    _markSampleShown();
    return RestaurantMenu(
      restaurant: own.restaurant,
      categories: FakeCatalogRepository.menu.categories,
      items: _menuPhotos(FakeCatalogRepository.menu).items,
    );
  }
}

/// The bookings catalog of a preview: the app's own services, or the
/// template's sample bookings home when the app has none.
class PreviewBookingCatalogRepository implements BookingCatalogRepository {
  PreviewBookingCatalogRepository({this.live, this.sampleWhenEmpty = true});

  /// The app's own catalog, null in a host with no backend.
  final BookingCatalogRepository? live;

  /// Whether an app with nothing of its own shows the template's sample
  /// bookings. False for a preview of the owner's OWN app: a sample service
  /// card carries the template's service id, and tapping it sends that id to
  /// the app's own server, which has never heard of it.
  final bool sampleWhenEmpty;

  final FakeBookingCatalogRepository _sample = FakeBookingCatalogRepository();

  @override
  Future<BookingHome> home() async {
    final own = await live?.home();
    if (!sampleWhenEmpty) {
      if (own != null) return own;
      throw StateError('preview has no bookings');
    }
    if (own == null) {
      _markSampleShown();
      return _homePhotos(await _sample.home());
    }
    if (own.specialties.isEmpty &&
        own.featuredSpecialists.isEmpty &&
        own.nearbyVenues.isEmpty) {
      _markSampleShown();
      return _homePhotos(await _sample.home());
    }
    return _homePhotos(own);
  }

  @override
  Future<BookingServiceDetail> serviceDetail(String serviceId) async {
    if (live != null) {
      try {
        return await live!.serviceDetail(serviceId);
      } catch (_) {
        // The live call failed, so the sample below is not the app's own
        // data: mark it, or the screen claims to work while showing a sample.
        if (!sampleWhenEmpty) rethrow;
        _markSampleShown();
        // Not one of the app's services: it is a sample card.
      }
    }
    if (!sampleWhenEmpty) throw StateError('preview has no service');
    return _sample.serviceDetail(serviceId);
  }

  @override
  Future<BookingSpecialist> specialist(String specialistId) async {
    if (live != null) {
      try {
        return await live!.specialist(specialistId);
      } catch (_) {
        // The live call failed, so the sample below is not the app's own
        // data: mark it, or the screen claims to work while showing a sample.
        if (!sampleWhenEmpty) rethrow;
        _markSampleShown();
        // Not one of the app's specialists: it is a sample card.
      }
    }
    if (!sampleWhenEmpty) throw StateError('preview has no specialist');
    return _sample.specialist(specialistId);
  }

  @override
  Future<BookingVenueDetail> venueDetail(String venueId) async {
    if (live != null) {
      try {
        return await live!.venueDetail(venueId);
      } catch (_) {
        // The live call failed, so the sample below is not the app's own
        // data: mark it, or the screen claims to work while showing a sample.
        if (!sampleWhenEmpty) rethrow;
        _markSampleShown();
        // Not one of the app's venues: it is a sample card.
      }
    }
    if (!sampleWhenEmpty) throw StateError('preview has no venue');
    return _sample.venueDetail(venueId);
  }
}

/// The branches of a preview: the app's own branches, or the template's
/// sample branches when the app has none.
class PreviewBookingBranchesRepository implements BookingBranchesRepository {
  PreviewBookingBranchesRepository({this.live, this.sampleWhenEmpty = true});

  /// The app's own branches, null in a host with no backend.
  final BookingBranchesRepository? live;

  /// False for a preview of the owner's OWN app, whose branches are the only
  /// ones it has.
  final bool sampleWhenEmpty;

  final FakeBookingBranchesRepository _sample =
      FakeBookingBranchesRepository();

  @override
  Future<List<Branch>> list() async {
    final own = await live?.list();
    if (own != null && own.isNotEmpty) return own;
    if (!sampleWhenEmpty) return own ?? const <Branch>[];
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
