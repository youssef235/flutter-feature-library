import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_catalog_config.dart';
import 'domain/entities/store_product.dart';
import 'domain/repositories/store_catalog_repository.dart';
import 'data/repositories/fake_store_catalog_repository.dart';
import 'presentation/cubit/store_catalog_cubit.dart';
import 'presentation/cubit/store_reviews_cubit.dart';
import 'presentation/screens/store_categories_screen.dart';
import 'presentation/screens/store_home_screen.dart';
import 'presentation/screens/store_reviews_screen.dart';

/// The `store_catalog` feature module: the store template's catalog
/// (designs store/s1-s4), ready to drop into any host app.
///
/// Inject [SpringBootStoreCatalogRepository] to run against the platform
/// backend; the default [FakeStoreCatalogRepository] keeps the feature
/// fully usable offline.
///
/// Mount-time behavior is set through [StoreCatalogConfig] (rule 9), never
/// by editing feature code.
final class StoreCatalogFeature extends FeatureModule {
  StoreCatalogFeature({
    StoreCatalogRepository? repository,
    this.config = const StoreCatalogConfig(),
    this.cartRoute,
    this.onEmptyStoreAction,
    this.searchHint,
  }) : _repositoryOverride = repository;

  /// The host's cart count, passed down the way it passes the cart bar: the
  /// catalog never imports the cart feature (rule 11). Null hides the badge.
  /// Every screen that shows a bag reads it, so one add moves them all.
  ValueListenable<int>? get cartCount => _cartCount;
  set cartCount(ValueListenable<int>? value) {
    _cartCount = value;
    _cubit.cartCount = value;
  }

  ValueListenable<int>? _cartCount;

  /// The host's add-to-cart. Null means the card shows no button at all: a
  /// button that does nothing is worse than no button.
  void Function(StoreProduct product)? onAddToCart;

  /// The host's add-to-cart that answers: true when the line really landed.
  /// The product page shows the truth and nothing else. Null keeps the
  /// event path, which the host's own link listens to.
  Future<bool> Function(
    StoreProduct product, {
    required String sizeLabel,
    required String colorLabel,
    required int quantity,
  })?
  get onAddRequest => _addRequest;
  set onAddRequest(
    Future<bool> Function(
      StoreProduct product, {
      required String sizeLabel,
      required String colorLabel,
      required int quantity,
    })?
    value,
  ) {
    _addRequest = value;
    _cubit.addRequest = value;
  }

  Future<bool> Function(
    StoreProduct product, {
    required String sizeLabel,
    required String colorLabel,
    required int quantity,
  })?
  _addRequest;

  /// The host's way to the products page, for an empty store in the owner's
  /// own preview. Null keeps the customer-facing empty state as it is.
  void Function()? onEmptyStoreAction;

  /// The host's own card on the store home, under the categories: the app's
  /// entry to something the store itself does not own (the prescription, for
  /// a pharmacy). Null draws nothing, so a plain store is unchanged.
  WidgetBuilder? homeEntry;

  /// Set by a host that previews the template under another name (the
  /// platform preview shows the owner's app name). Null shows the store's own.
  static String? storeNameOverride;

  static const String homeRoute = '/store';

  /// The categories index: the target of the store's "الأقسام" tab.
  static const String categoriesRoute = '/store-categories';
  static const String reviewsRoute = '/store-reviews';

  /// The mounted configuration; defaults match module.yaml.
  final StoreCatalogConfig config;

  /// Route the product screen's cart icon opens; null hides the icon.
  final String? cartRoute;

  /// The word the home's search bar offers, written by the host for the
  /// template it is building: a pharmacy searches «دوا أو منتج», a store
  /// «قطعة أو ماركة». Null keeps the feature's own fallback, so a host that
  /// says nothing never gets an empty bar.
  final String? searchHint;

  final StoreCatalogRepository? _repositoryOverride;
  late final StoreCatalogRepository _repository;
  late final StoreCatalogCubit _cubit;
  late final StoreReviewsCubit _reviewsCubit;

  /// The live cubit, available after [init].
  StoreCatalogCubit get cubit => _cubit;

  /// The live reviews cubit (design s13), available after [init].
  StoreReviewsCubit get reviewsCubit => _reviewsCubit;

  @override
  String get id => 'store_catalog';

  @override
  String get title => 'Store Catalog';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeStoreCatalogRepository();
    _cubit = StoreCatalogCubit(
      repository: _repository,
      eventBus: context.eventBus,
      cartRoute: cartRoute,
      reviewsRoute: config.reviewsEnabled
          ? StoreCatalogFeature.reviewsRoute
          : null,
    )..cartCount = _cartCount;
    _reviewsCubit = StoreReviewsCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
    _cubit.reviewsLoader = _reviewsCubit.loadFor;
    // The screen carries its own composer, so the CTA opens a real sheet.
    _reviewsCubit.canWriteReview = config.reviewsEnabled;
  }

  /// Entry point for hosts: loads the store home.
  void load() => _cubit.load();

  /// Entry point for hosts: loads one product's reviews (design s13).
  void openReviews(String productId) => _reviewsCubit.loadFor(productId);

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: StoreHomeScreen(
        config: config,
        cartCount: cartCount,
        onAddToCart: onAddToCart,
        onEmptyStoreAction: onEmptyStoreAction,
        homeEntry: homeEntry,
        searchHint: searchHint,
      ),
    ),
    categoriesRoute: (context) =>
        BlocProvider.value(value: _cubit, child: const StoreCategoriesScreen()),
    if (config.reviewsEnabled)
      reviewsRoute: (context) => BlocProvider.value(
        value: _reviewsCubit,
        child: const StoreReviewsScreen(),
      ),
  };
}
