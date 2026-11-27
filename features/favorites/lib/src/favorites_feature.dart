import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'favorites_config.dart';
import 'domain/repositories/favorites_repository.dart';
import 'data/repositories/fake_favorites_repository.dart';
import 'presentation/cubit/favorites_cubit.dart';
import 'presentation/screens/favorites_screen.dart';

/// The `favorites` feature module: the signed-in user's favorite dishes
/// (design restaurant/r14), ready to drop into any host app.
///
/// Inject [SpringBootFavoritesRepository] to run against the platform
/// backend; the default [FakeFavoritesRepository] keeps the feature
/// fully usable offline.
///
/// Mount-time behavior is set through [FavoritesConfig] (rule 9), never
/// by editing feature code.
final class FavoritesFeature extends FeatureModule {
  FavoritesFeature({
    FavoritesRepository? repository,
    this.config = const FavoritesConfig(),
  }) : _repositoryOverride = repository;

  static const String favoritesRoute = '/favorites';

  /// The mounted configuration; defaults match module.yaml.
  final FavoritesConfig config;

  final FavoritesRepository? _repositoryOverride;
  late final FavoritesRepository _repository;
  late final FavoritesCubit _cubit;

  /// The live cubit, available after [init].
  FavoritesCubit get cubit => _cubit;

  @override
  String get id => 'favorites';

  @override
  String get title => 'Favorites';

  @override
  String get initialRoute => favoritesRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeFavoritesRepository();
    _cubit = FavoritesCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts: loads the signed-in user's favorites.
  Future<void> loadFor(String userId) => _cubit.loadFor(userId);

  /// Incoming contract: the host forwards a "favorite this dish" intent
  /// from another feature (the catalog's heart button).
  Future<void> onDishFavorited({
    required String itemId,
    required String itemName,
    required double price,
    required double rating,
  }) => _cubit.onDishFavorited(
    itemId: itemId,
    itemName: itemName,
    price: price,
    rating: rating,
  );

  @override
  Map<String, WidgetBuilder> get routes => {
    favoritesRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: FavoritesScreen(config: config),
    ),
  };
}
