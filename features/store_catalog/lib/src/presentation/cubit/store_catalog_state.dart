part of 'store_catalog_cubit.dart';

enum StoreCatalogStatus { loading, ready, failure }

/// Immutable view model for the store catalog screens: home, the open
/// listing, and the open product detail ride one cubit.
final class StoreCatalogState {
  const StoreCatalogState({
    this.status = StoreCatalogStatus.loading,
    this.home,
    this.listingStatus = StoreCatalogStatus.loading,
    this.listingCategory,
    this.listingProducts = const [],
    this.listingSort = StoreSort.bestSelling,
    this.detailStatus = StoreCatalogStatus.loading,
    this.selectedProduct,
    this.errorMessage,
  });

  final StoreCatalogStatus status;
  final StoreHome? home;

  final StoreCatalogStatus listingStatus;
  final StoreCategory? listingCategory;
  final List<StoreProduct> listingProducts;
  final StoreSort listingSort;

  final StoreCatalogStatus detailStatus;
  final StoreProduct? selectedProduct;

  final String? errorMessage;

  StoreCatalogState copyWith({
    StoreCatalogStatus? status,
    StoreHome? home,
    StoreCatalogStatus? listingStatus,
    StoreCategory? listingCategory,
    List<StoreProduct>? listingProducts,
    StoreSort? listingSort,
    StoreCatalogStatus? detailStatus,
    StoreProduct? selectedProduct,
    String? Function()? errorMessage,
  }) =>
      StoreCatalogState(
        status: status ?? this.status,
        home: home ?? this.home,
        listingStatus: listingStatus ?? this.listingStatus,
        listingCategory: listingCategory ?? this.listingCategory,
        listingProducts: listingProducts ?? this.listingProducts,
        listingSort: listingSort ?? this.listingSort,
        detailStatus: detailStatus ?? this.detailStatus,
        selectedProduct: selectedProduct ?? this.selectedProduct,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
