import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_favorites_config.dart';
import 'domain/repositories/store_favorites_repository.dart';
import 'data/repositories/fake_store_favorites_repository.dart';
import 'presentation/cubit/store_favorites_cubit.dart';
import 'presentation/screens/store_favorites_screen.dart';

/// The `store_favorites` feature module: the store template's favorites
/// grid (design store/so1), ready to drop into any host app.
///
/// Inject [SpringBootStoreFavoritesRepository] to run against the
/// platform backend; the default [FakeStoreFavoritesRepository] keeps
/// the feature fully usable offline. A card tap leaves as
/// StoreFavoriteProductOpened on the bus — never by import (rule 11).
final class StoreFavoritesFeature extends FeatureModule {
  StoreFavoritesFeature({
    StoreFavoritesRepository? repository,
    this.config = const StoreFavoritesConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/store-favorites';

  /// The mounted configuration; defaults match module.yaml.
  final StoreFavoritesConfig config;

  /// The account whose favorites load; hosts pass the signed-in user's id.
  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  final StoreFavoritesRepository? _repositoryOverride;
  late final StoreFavoritesRepository _repository;
  late final StoreFavoritesCubit _cubit;

  /// The live cubit, available after [init].
  StoreFavoritesCubit get cubit => _cubit;

  @override
  String get id => 'store_favorites';

  @override
  String get title => 'Store Favorites';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeStoreFavoritesRepository();
    _cubit = StoreFavoritesCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts: loads the favorites grid.
  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: StoreFavoritesScreen(
        userId: userId,
        gridColumns: config.gridColumns,
      ),
    ),
  };
}
