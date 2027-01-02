import '../../store_catalog_strings.dart';
import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_product.dart';
import '../../domain/repositories/store_catalog_repository.dart';
import '../../store_catalog_events.dart';

part 'store_catalog_state.dart';

/// Coordinates the store catalog (designs s1-s4): the home bundle, one
/// category's sorted listing, and the product detail. Pure UI + events
/// (rule 12): add-to-cart goes out as StoreProductAddedToCart; the cubit
/// never knows about the cart.
final class StoreCatalogCubit extends Cubit<StoreCatalogState> {
  StoreCatalogCubit({
    required StoreCatalogRepository repository,
    required EventBus eventBus,
    this.cartRoute,
    this.signInRoute,
    this.reviewsRoute,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreCatalogState());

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


  /// Host-supplied route of the cart (rule 11: no import of the cart
  /// feature). Null hides the cart shortcut on the product screen and the bag
  /// in the home header.
  ///
  /// A host that hides the cart's route (a preview whose selection leaves the
  /// cart out) must clear this too: an icon that pushes a route nobody
  /// registered does nothing at all, and a control that does nothing is a
  /// defect, not a shortcut.
  String? cartRoute;

  /// Host-supplied route of the sign-in page. Null keeps the heart's answer
  /// a sentence with no button to go there.
  final String? signInRoute;

  /// Clears the cart shortcut when its route is not part of the app.
  void clearCartRoute() => cartRoute = null;

  /// The reviews route, when the catalog's config has reviews on. Null keeps
  /// the rating line on the product page plain text, with nothing to open.
  final String? reviewsRoute;

  /// Loads one product's reviews before the reviews route is pushed. Set by
  /// the feature, so the product screen reaches the reviews cubit without
  /// importing it.
  Future<void> Function(String productId)? reviewsLoader;

  /// The host's live cart count, so every screen with a bag shows the same
  /// number at the same moment. Null hides the badge.
  ValueListenable<int>? cartCount;

  /// True only when the host really saves favourites and has a screen to show
  /// them. Measured on the pharmacy template: the feature is not part of it,
  /// so the heart flipped nothing and there was no favourites screen — a
  /// button that promises something nobody can open.
  bool canFavorite = false;

  final StoreCatalogRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// How long the search field waits after the last keystroke before it
  /// asks the server.
  static const Duration searchTypingDelay = Duration(milliseconds: 300);

  Timer? _searchTyping;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  Future<void> load() async {
    _retryLoad = () => load();
    emit(state.copyWith(status: StoreCatalogStatus.loading));
    try {
      final home = await _repository.home().timeout(
        const Duration(seconds: 25),
      );
      emit(state.copyWith(status: StoreCatalogStatus.ready, home: home));
      // A store with products must never show an empty home: with no flash
      // and no new items, the store's featured picks stand in under a plain
      // heading. Only when the server sent none does the newest listing fill
      // the row.
      if (home.flashProducts.isEmpty && home.newProducts.isEmpty) {
        if (home.featuredProducts.isNotEmpty) {
          emit(
            state.copyWith(
              latestProducts: home.featuredProducts.take(8).toList(),
            ),
          );
        } else {
          await _loadLatest();
        }
      }
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          status: StoreCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: StoreCatalogStatus.failure,
          errorMessage: () => StoreCatalogStrings.forAppLanguage.loadFailed,
        ),
      );
    }
  }

  /// Re-reads the home bundle without blanking the page: a tab coming back
  /// to the front must show the owner's newest products and prices, not a
  /// spinner. A failure leaves what the customer is reading untouched.
  Future<void> refresh() async {
    if (state.status != StoreCatalogStatus.ready) return load();
    try {
      final home = await _repository.home().timeout(
        const Duration(seconds: 25),
      );
      if (isClosed) return;
      emit(state.copyWith(status: StoreCatalogStatus.ready, home: home));
      if (home.flashProducts.isEmpty && home.newProducts.isEmpty) {
        if (home.featuredProducts.isNotEmpty) {
          emit(
            state.copyWith(
              latestProducts: home.featuredProducts.take(8).toList(),
            ),
          );
        } else {
          await _loadLatest();
        }
      }
    } catch (_) {
      // Keep the page the customer is on; the next pull tries again.
    }
  }

  /// The fallback row: the store's newest products, capped so the home keeps
  /// its shape. A failure leaves the home as it was (no invented data).
  Future<void> _loadLatest() async {
    try {
      final products = await _repository.allProducts(StoreSort.newest);
      if (isClosed) return;
      emit(state.copyWith(latestProducts: products.take(12).toList()));
    } catch (_) {
      // Nothing to add: the home shows whatever it already had.
    }
  }

  /// Loads one category's listing (design s3).
  Future<void> openCategory(
    StoreCategory category, {
    StoreSort sort = StoreSort.bestSelling,
  }) async {
    _retryLoad = () => openCategory(category, sort: sort);
    emit(
      state.copyWith(
        listingStatus: StoreCatalogStatus.loading,
        listingCategory: category,
        listingAll: false,
        listingSort: sort,
      ),
    );
    try {
      final products = await _repository.products(category.id, sort);
      emit(
        state.copyWith(
          listingStatus: StoreCatalogStatus.ready,
          listingProducts: products,
        ),
      );
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          listingStatus: StoreCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Every product in the store, for a section that offers "عرض الكل".
  Future<void> openAll({StoreSort sort = StoreSort.bestSelling}) async {
    _retryLoad = () => openAll(sort: sort);
    emit(
      state.copyWith(
        listingStatus: StoreCatalogStatus.loading,
        listingAll: true,
        listingSort: sort,
      ),
    );
    try {
      final products = await _repository.allProducts(sort);
      emit(
        state.copyWith(
          listingStatus: StoreCatalogStatus.ready,
          listingProducts: products,
        ),
      );
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          listingStatus: StoreCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Re-reads whatever listing is open, so a screen the customer comes back
  /// to shows the owner's newest products and prices. Quiet: it keeps the
  /// rows on screen until the fresh ones arrive.
  Future<void> refreshListing() async {
    final category = state.listingCategory;
    final all = state.listingAll;
    if (!all && category == null) return;
    try {
      final products = all
          ? await _repository.allProducts(state.listingSort)
          : await _repository.products(category!.id, state.listingSort);
      if (isClosed) return;
      emit(
        state.copyWith(
          listingStatus: StoreCatalogStatus.ready,
          listingProducts: products,
        ),
      );
    } catch (_) {
      // Keep the rows the customer is reading; the next pull tries again.
    }
  }

  /// Re-runs the open search quietly, so a result that changed on the server
  /// (a price, a sold-out item) shows up when the customer comes back to it.
  Future<void> refreshSearch() async {
    final query = state.searchQuery;
    if (query.trim().isEmpty) return;
    try {
      final results = await _repository.search(query, state.searchSort);
      if (isClosed) return;
      emit(
        state.copyWith(
          searchStatus: StoreCatalogStatus.ready,
          searchResults: results,
        ),
      );
    } catch (_) {
      // Keep the results on screen.
    }
  }

  /// Re-sorts the open listing (design s3 sort chips).
  Future<void> changeSort(StoreSort sort) async {
    if (state.listingAll) {
      await openAll(sort: sort);
      return;
    }
    final category = state.listingCategory;
    if (category == null) return;
    await openCategory(category, sort: sort);
  }

  /// Loads one product's detail (design s4).
  Future<void> openProduct(String productId) async {
    _retryLoad = () => openProduct(productId);
    emit(state.copyWith(detailStatus: StoreCatalogStatus.loading));
    try {
      final product = await _repository.product(productId);
      emit(
        state.copyWith(
          detailStatus: StoreCatalogStatus.ready,
          selectedProduct: product,
        ),
      );
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          detailStatus: StoreCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Opens the search screen (design s5). The "ترند دلوقتي" chips come from
  /// this app's own catalog, so a chip always finds something: the backend's
  /// list was hand-written and several chips returned zero results.
  Future<void> openSearch() async {
    if (state.searchTrends.isNotEmpty) return;
    try {
      final home = state.home ?? await _repository.home();
      emit(state.copyWith(searchTrends: _trendsFrom(home)));
    } catch (_) {
      // The chips are a shortcut, not the screen: when the catalog cannot be
      // read the search still opens, without them.
    }
  }

  /// Chips from real products: brands first (short and chip-sized), then the
  /// product names, at most six and never a repeat.
  static List<String> _trendsFrom(StoreHome home) {
    final out = <String>[];
    void add(String value) {
      final label = value.trim();
      if (label.isEmpty || out.length >= 6 || out.contains(label)) return;
      out.add(label);
    }

    final products = [...home.flashProducts, ...home.newProducts];
    for (final product in products) {
      add(product.brand);
    }
    for (final product in products) {
      add(product.name);
    }
    return out;
  }

  /// A keystroke in the search field.
  ///
  /// Measured on the live store app: typing «سنيكرز» sent six requests, one
  /// per letter, each about a second - and an early answer that landed late
  /// could replace the results of a newer query. The field now waits for a
  /// pause; a submitted query or a sort tap still goes at once.
  void searchTyping(String query, {StoreSort sort = StoreSort.bestSelling}) {
    _searchTyping?.cancel();
    _searchTyping = Timer(searchTypingDelay, () => search(query, sort: sort));
  }

  @override
  Future<void> close() {
    _searchTyping?.cancel();
    return super.close();
  }

  /// Runs a search (design s5); a blank query clears the results.
  Future<void> search(
    String query, {
    StoreSort sort = StoreSort.bestSelling,
  }) async {
    _retryLoad = () => search(query, sort: sort);
    final needle = query.trim();
    if (needle.isEmpty) {
      emit(
        state.copyWith(
          searchStatus: StoreCatalogStatus.ready,
          searchQuery: '',
          searchResults: const [],
          searchSort: sort,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        searchStatus: StoreCatalogStatus.loading,
        searchQuery: needle,
        searchSort: sort,
      ),
    );
    try {
      final results = await _repository.search(needle, sort);
      // A slower earlier query must not replace a newer one's results.
      if (state.searchQuery != needle) return;
      emit(
        state.copyWith(
          searchStatus: StoreCatalogStatus.ready,
          searchResults: results,
        ),
      );
    } on StoreCatalogException catch (e) {
      emit(
        state.copyWith(
          searchStatus: StoreCatalogStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// The product with this id, wherever it is already loaded: the screen that
  /// opened it, the listing, the newest list, the search results or the home's
  /// own sections. A preview cart prices a line from here, because the fake
  /// cart only knows the store demo's eight products.
  StoreProduct? productById(String id) {
    final s = state;
    final loaded = <StoreProduct?>[
      s.selectedProduct,
      ...s.listingProducts,
      ...s.latestProducts,
      ...s.searchResults,
      ...?s.home?.flashProducts,
      ...?s.home?.newProducts,
      ...?s.home?.featuredProducts,
    ];
    for (final product in loaded) {
      if (product != null && product.id == id) return product;
    }
    return null;
  }

  /// The host's answering add-to-cart, when it offers one.
  Future<bool> Function(
    StoreProduct product, {
    required String sizeLabel,
    required String colorLabel,
    required int quantity,
  })?
  addRequest;

  /// The أضف للسلة tap: the cart module (later) picks the event up.
  ///
  /// True only when the add really happened, false when it did not, null
  /// when this feature cannot know: with the host's own answering hook the
  /// answer is the cart's; otherwise the event goes out to the host's link
  /// and nothing here can see the cart (rule 11), so the screen must not
  /// claim either way.
  Future<bool?> addToCart({
    required String sizeLabel,
    required String colorLabel,
    required int quantity,
  }) async {
    final product = state.selectedProduct;
    if (product == null) return false;
    final hook = addRequest;
    if (hook != null) {
      return hook(
        product,
        sizeLabel: sizeLabel,
        colorLabel: colorLabel,
        quantity: quantity,
      );
    }
    _eventBus.emit(
      StoreProductAddedToCart(
        productId: product.id,
        productName: product.name,
        sizeLabel: sizeLabel,
        colorLabel: colorLabel,
        quantity: quantity,
        unitPrice: product.price,
      ),
    );
    return null;
  }

  /// Host entry: the ids the signed-in user has hearted (the truth from
  /// the favorites feature). Also reverts an optimistic toggle the server
  /// refused.
  void setFavoriteIds(Set<String> ids) =>
      emit(state.copyWith(favoriteIds: Set.unmodifiable(ids)));

  /// Host entry: the server answered `feature_disabled`, so this app has no
  /// favourites at all. The heart goes away for the rest of the session —
  /// a control the customer cannot use must not be on screen, and a refusal
  /// is never swallowed in silence.
  void hideFavorite() {
    canFavorite = false;
    // The flag lives on the cubit, not the state, so the screens only redraw
    // when the state moves: the empty set is that move.
    emit(state.copyWith(favoriteIds: const <String>{}));
  }

  /// Host entry: whether a signed-in customer is present. The host is the
  /// only one who knows, and the heart behaves differently for each.
  void setSignedIn(bool signedIn) {
    if (state.signedIn == signedIn) return;
    emit(state.copyWith(signedIn: signedIn));
  }

  /// The heart tap: flips the heart at once and asks the host to persist
  /// it; the host pushes the real set back through [setFavoriteIds].
  ///
  /// Returns false, and changes nothing, when nobody is signed in: there is
  /// nobody to keep the heart for, so the caller tells the customer to sign
  /// in instead of leaving a button that flips and reverts.
  bool toggleFavorite(StoreProduct product) {
    if (!state.signedIn) {
      emit(state.copyWith(favoritePrompt: state.favoritePrompt + 1));
      return false;
    }
    final want = !state.favoriteIds.contains(product.id);
    final next = {...state.favoriteIds};
    want ? next.add(product.id) : next.remove(product.id);
    emit(state.copyWith(favoriteIds: Set.unmodifiable(next)));
    _eventBus.emit(
      StoreFavoriteToggleRequested(
        productId: product.id,
        productName: product.name,
        price: product.price,
        rating: product.rating,
        favorite: want,
      ),
    );
    return true;
  }
}
