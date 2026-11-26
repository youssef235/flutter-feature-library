import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'loyalty_config.dart';
import 'domain/repositories/loyalty_repository.dart';
import 'data/repositories/fake_loyalty_repository.dart';
import 'presentation/cubit/loyalty_cubit.dart';
import 'presentation/screens/loyalty_screen.dart';

/// The `loyalty` feature module: loyalty points wallet (design
/// restaurant/ro3), ready to drop into any host app.
///
/// Inject [SpringBootLoyaltyRepository] to run against the platform
/// backend; the default [FakeLoyaltyRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [LoyaltyConfig] (rule 9), never by
/// editing feature code.
final class LoyaltyFeature extends FeatureModule {
  LoyaltyFeature({
    LoyaltyRepository? repository,
    this.config = const LoyaltyConfig(),
  }) : _repositoryOverride = repository;

  static const String loyaltyRoute = '/loyalty';

  /// The mounted configuration; defaults match module.yaml.
  final LoyaltyConfig config;

  final LoyaltyRepository? _repositoryOverride;
  late final LoyaltyRepository _repository;
  late final LoyaltyCubit _cubit;

  /// The live cubit, available after [init].
  LoyaltyCubit get cubit => _cubit;

  @override
  String get id => 'loyalty';

  @override
  String get title => 'Loyalty';

  @override
  String get initialRoute => loyaltyRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeLoyaltyRepository();
    _cubit = LoyaltyCubit(
        repository: _repository, eventBus: context.eventBus);
  }

  /// Entry point for hosts: remembers the signed-in user and loads their
  /// wallet.
  void loadFor(String userId) => _cubit.loadFor(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
        loyaltyRoute: (context) => BlocProvider.value(
              value: _cubit,
              child: LoyaltyScreen(config: config),
            ),
      };
}
