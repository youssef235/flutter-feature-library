import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'catalog_config.dart';
import 'domain/repositories/catalog_repository.dart';
import 'data/repositories/fake_catalog_repository.dart';
import 'presentation/cubit/catalog_cubit.dart';
import 'presentation/screens/dish_detail_screen.dart';
import 'presentation/screens/menu_screen.dart';

/// The `catalog` feature module: a restaurant/store menu browser with
/// dish customization, ready to drop into any host app.
///
/// Inject [SpringBootCatalogRepository] to run against the platform
/// backend; the default [FakeCatalogRepository] keeps the feature fully
/// usable offline with the design's seeded Arabic menu.
///
/// Mount-time behavior is set through [CatalogConfig] (rule 9), never by
/// editing feature code.
final class CatalogFeature extends FeatureModule {
  CatalogFeature({
    CatalogRepository? repository,
    this.config = const CatalogConfig(),
  }) : _repositoryOverride = repository;

  /// Host-supplied pinned cart bar for the menu (rule 11: the host builds
  /// it from the cart feature, this feature never imports it).
  WidgetBuilder? cartBarBuilder;

  /// The host's cart button for the menu header ("أيقونة السلة برقم"): the
  /// catalog draws the slot, the host draws the button from the cart feature
  /// (rule 11: features never import each other). Null leaves the header as
  /// it was, so no button is ever drawn that cannot do anything.
  WidgetBuilder? headerActionBuilder;

  static const String menuRoute = '/catalog/menu';
  static const String dishRoute = '/catalog/dish';

  /// The mounted configuration; defaults match module.yaml.
  final CatalogConfig config;

  final CatalogRepository? _repositoryOverride;
  late final CatalogRepository _repository;
  late final CatalogCubit _cubit;

  /// The live cubit, available after [init].
  CatalogCubit get cubit => _cubit;

  @override
  String get id => 'catalog';

  @override
  String get title => 'Catalog';

  @override
  String get initialRoute => menuRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? const FakeCatalogRepository();
    _cubit = CatalogCubit(repository: _repository, eventBus: context.eventBus);
  }

  /// Entry point for hosts: loads a restaurant's menu. The app uses
  /// [FakeCatalogRepository.sampleRestaurantId].
  Future<void> loadRestaurant(String restaurantId) => _cubit.load(restaurantId);

  @override
  Map<String, WidgetBuilder> get routes => {
    menuRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: MenuScreen(
        headerAction: headerActionBuilder?.call(context),
        config: config,
        cartBar: cartBarBuilder?.call(context),
        onItemTap: (_) => Navigator.of(context).pushNamed(dishRoute),
      ),
    ),
    dishRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: DishDetailScreen(
        config: config,
        onAdded: () => Navigator.of(context).pop(),
      ),
    ),
  };
}
