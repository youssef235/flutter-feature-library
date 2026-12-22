part of 'store_catalog_cubit.dart';

enum StoreCatalogStatus { loading, ready, failure }

/// Immutable view model for the store catalog screens: home, the open
/// listing, and the open product detail ride one cubit.
final class StoreCatalogState {
  const StoreCatalogState({
    this.status = StoreCatalogStatus.loading,
    this.home,
    this.latestProducts = const [],
    this.listingStatus = StoreCatalogStatus.loading,
    this.listingCategory,
    this.listingAll = false,
    this.listingProducts = const [],
    this.listingSort = StoreSort.bestSelling,
    this.detailStatus = StoreCatalogStatus.loading,
    this.selectedProduct,
    this.searchStatus = StoreCatalogStatus.ready,
    this.searchQuery = '',
    this.searchResults = const [],
    this.searchTrends = const [],
    this.searchSort = StoreSort.bestSelling,
    this.errorMessage,
    this.favoriteIds = const {},
    this.signedIn = true,
    this.favoritePrompt = 0,
  });

  final StoreCatalogStatus status;
  final StoreHome? home;

  /// The store's own products, newest first, loaded only when the home has
  /// no flash and no new items: a store with products never shows an empty
  /// home.
  final List<StoreProduct> latestProducts;

  final StoreCatalogStatus listingStatus;
  final StoreCategory? listingCategory;

  /// True when the listing shows every product in the store ("عرض الكل")
  /// rather than one category.
  final bool listingAll;
  final List<StoreProduct> listingProducts;
  final StoreSort listingSort;

  final StoreCatalogStatus detailStatus;
  final StoreProduct? selectedProduct;

  final StoreCatalogStatus searchStatus;
  final String searchQuery;
  final List<StoreProduct> searchResults;
  final List<String> searchTrends;
  final StoreSort searchSort;

  final String? errorMessage;

  /// Product ids the signed-in user has hearted (pushed by the host).
  final Set<String> favoriteIds;

  /// Whether a customer is signed in (pushed by the host). A heart can only
  /// be kept for one, so without it the tap says why instead of flipping
  /// and reverting under the finger.
  final bool signedIn;

  /// Counts heart taps made with nobody signed in: the page watches it and
  /// says «سجّل دخولك الأول». A counter, not a flag, so the second tap says
  /// it again.
  final int favoritePrompt;

  StoreCatalogState copyWith({
    StoreCatalogStatus? status,
    StoreHome? home,
    List<StoreProduct>? latestProducts,
    StoreCatalogStatus? listingStatus,
    StoreCategory? listingCategory,
    bool? listingAll,
    List<StoreProduct>? listingProducts,
    StoreSort? listingSort,
    StoreCatalogStatus? detailStatus,
    StoreProduct? selectedProduct,
    StoreCatalogStatus? searchStatus,
    String? searchQuery,
    List<StoreProduct>? searchResults,
    List<String>? searchTrends,
    StoreSort? searchSort,
    String? Function()? errorMessage,
    Set<String>? favoriteIds,
    bool? signedIn,
    int? favoritePrompt,
  }) => StoreCatalogState(
    status: status ?? this.status,
    home: home ?? this.home,
    latestProducts: latestProducts ?? this.latestProducts,
    listingStatus: listingStatus ?? this.listingStatus,
    listingCategory: listingCategory ?? this.listingCategory,
    listingAll: listingAll ?? this.listingAll,
    listingProducts: listingProducts ?? this.listingProducts,
    listingSort: listingSort ?? this.listingSort,
    detailStatus: detailStatus ?? this.detailStatus,
    selectedProduct: selectedProduct ?? this.selectedProduct,
    searchStatus: searchStatus ?? this.searchStatus,
    searchQuery: searchQuery ?? this.searchQuery,
    searchResults: searchResults ?? this.searchResults,
    searchTrends: searchTrends ?? this.searchTrends,
    searchSort: searchSort ?? this.searchSort,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    signedIn: signedIn ?? this.signedIn,
    favoritePrompt: favoritePrompt ?? this.favoritePrompt,
  );
}
