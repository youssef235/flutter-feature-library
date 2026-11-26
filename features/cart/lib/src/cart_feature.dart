import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'cart_config.dart';
import 'domain/repositories/cart_repository.dart';
import 'data/repositories/fake_cart_repository.dart';
import 'presentation/cubit/cart_cubit.dart';
import 'presentation/screens/cart_screen.dart';

/// The `cart` feature module: the signed-in user's cart with
/// customization merging, coupons and totals, ready to drop into any
/// host app.
///
/// Inject [SpringBootCartRepository] to run against the platform
/// backend; the default [FakeCartRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [CartConfig] (rule 9), never by
/// editing feature code.
final class CartFeature extends FeatureModule {
  CartFeature({
    CartRepository? repository,
    this.config = const CartConfig(),
  }) : _repositoryOverride = repository;

  static const String cartRoute = '/cart';

  /// The mounted configuration; defaults match module.yaml.
  final CartConfig config;

  final CartRepository? _repositoryOverride;
  late final CartRepository _repository;
  late final CartCubit _cubit;

  /// The live cubit, available after [init].
  CartCubit get cubit => _cubit;

  @override
  String get id => 'cart';

  @override
  String get title => 'Cart';

  @override
  String get initialRoute => cartRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeCartRepository();
    _cubit = CartCubit(
        repository: _repository, eventBus: context.eventBus, config: config);
  }

  /// Entry point for hosts: loads the signed-in user's cart. Safe to
  /// call again after a user switch.
  Future<void> loadFor(String userId) => _cubit.loadFor(userId);

  /// Incoming contract: the host forwards a customized dish here when
  /// another feature (the catalog) emits its add-to-cart event.
  Future<void> onDishAdded({
    required String itemId,
    required String itemName,
    String? sizeLabel,
    List<String> extraLabels = const [],
    required int quantity,
    required double unitPrice,
  }) =>
      _cubit.addDish(
        itemId: itemId,
        itemName: itemName,
        sizeLabel: sizeLabel,
        extraLabels: extraLabels,
        quantity: quantity,
        unitPrice: unitPrice,
      );

  @override
  Map<String, WidgetBuilder> get routes => {
        cartRoute: (context) => BlocProvider.value(
              value: _cubit,
              child: CartScreen(
                config: config,
                onAddMore: () => Navigator.of(context).pop(),
                onCheckout: () {},
              ),
            ),
      };
}
