import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_cart_config.dart';
import 'domain/repositories/store_cart_repository.dart';
import 'data/repositories/fake_store_cart_repository.dart';
import 'presentation/cubit/store_cart_cubit.dart';
import 'presentation/screens/store_cart_screen.dart';

/// The `store_cart` feature module: the store template's cart and
/// checkout (designs store/s6-s7), ready to drop into any host app.
///
/// Inject [SpringBootStoreCartRepository] to run against the platform
/// backend; the default [FakeStoreCartRepository] keeps the feature
/// fully usable offline. Catalog add-to-cart reaches this feature through
/// the host (which listens to StoreProductAddedToCart) and placed orders
/// leave through StoreOrderPlaced — never by import (rule 11).
final class StoreCartFeature extends FeatureModule {
  StoreCartFeature({
    StoreCartRepository? repository,
    this.config = const StoreCartConfig(),
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/store-cart';

  /// The mounted configuration; defaults match module.yaml.
  final StoreCartConfig config;

  final StoreCartRepository? _repositoryOverride;
  late final StoreCartRepository _repository;
  /// Set by the host: the user's real payment methods (labels, in the
  /// server's order) for the signed-in user. Null keeps cash on delivery.
  Future<List<String>> Function()? paymentMethodsLoader;

  /// Set by the host: the signed-in user's id. Read lazily by the cubit so an
  /// «أضف للسلة» that arrives before the cart screen opened still lands in
  /// that user's cart instead of being dropped.
  String? Function()? userIdProvider;

  late final StoreCartCubit _cubit;

  /// The live cubit, available after [init].
  StoreCartCubit get cubit => _cubit;

  @override
  String get id => 'store_cart';

  @override
  String get title => 'Store Cart';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository =
        _repositoryOverride ??
        FakeStoreCartRepository(
          freeShippingThreshold: config.freeShippingThreshold,
        );
    _cubit = StoreCartCubit(
      repository: _repository,
      eventBus: context.eventBus,
      // Read lazily: the host sets the loader after the features are built.
      loadPaymentMethods: () async => paymentMethodsLoader?.call() ?? const [],
      userIdProvider: () => userIdProvider?.call(),
    );
  }

  /// Entry point for hosts on sign-in: loads the user's cart.
  void loadFor(String userId) => _cubit.loadFor(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) =>
        BlocProvider.value(value: _cubit, child: const StoreCartScreen()),
  };
}
