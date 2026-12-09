import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'rating_config.dart';
import 'domain/entities/order_rating.dart';
import 'domain/repositories/ratings_repository.dart';
import 'data/repositories/fake_ratings_repository.dart';
import 'presentation/cubit/rating_cubit.dart';
import 'presentation/screens/rating_screen.dart';

/// The `rating` feature module: order + courier rating (design
/// restaurant/r13), ready to drop into any host app.
///
/// Inject [SpringBootRatingsRepository] to run against the platform
/// backend; the default [FakeRatingsRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [RatingConfig] (rule 9), never by
/// editing feature code.
final class RatingFeature extends FeatureModule {
  RatingFeature({
    RatingsRepository? repository,
    this.config = const RatingConfig(),
  }) : _repositoryOverride = repository;

  static const String ratingRoute = '/rating';

  /// The mounted configuration; defaults match module.yaml.
  final RatingConfig config;

  final RatingsRepository? _repositoryOverride;
  late final RatingsRepository _repository;
  late final RatingCubit _cubit;

  /// The live cubit, available after [init].
  RatingCubit get cubit => _cubit;

  @override
  String get id => 'rating';

  @override
  String get title => 'Rating';

  @override
  String get initialRoute => ratingRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeRatingsRepository();
    _cubit = RatingCubit(repository: _repository, eventBus: context.eventBus);
  }

  /// Entry point for hosts: remembers the signed-in user.
  void loadFor(String userId) => _cubit.loadFor(userId);

  /// Incoming contract: the host opens the form for a delivered order.
  void startRating(RatingContext context) => _cubit.startRating(context);

  /// Whether [orderId] already carries a rating. The host asks this so a
  /// delivered order it has rated stops offering «قيم»; the answer comes
  /// from the backend, so it survives a reload.
  Future<bool> isRated(int orderId) => _cubit.isRated(orderId);

  @override
  Map<String, WidgetBuilder> get routes => {
    ratingRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: RatingScreen(
        config: config,
        onSkip: () => Navigator.of(context).pop(),
      ),
    ),
  };
}
