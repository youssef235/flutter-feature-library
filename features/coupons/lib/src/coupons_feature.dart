import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'coupons_config.dart';
import 'domain/repositories/coupons_repository.dart';
import 'data/repositories/fake_coupons_repository.dart';
import 'presentation/cubit/coupons_cubit.dart';
import 'presentation/screens/coupons_screen.dart';

/// The `coupons` feature module: the coupon wallet (design
/// restaurant/ro2), ready to drop into any host app.
///
/// Inject [SpringBootCouponsRepository] to run against the platform
/// backend; the default [FakeCouponsRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [CouponsConfig] (rule 9), never by
/// editing feature code.
final class CouponsFeature extends FeatureModule {
  CouponsFeature({
    CouponsRepository? repository,
    this.config = const CouponsConfig(),
  }) : _repositoryOverride = repository;

  static const String couponsRoute = '/coupons';

  /// The mounted configuration; defaults match module.yaml.
  final CouponsConfig config;

  final CouponsRepository? _repositoryOverride;
  late final CouponsRepository _repository;
  late final CouponsCubit _cubit;

  /// The live cubit, available after [init].
  CouponsCubit get cubit => _cubit;

  @override
  String get id => 'coupons';

  @override
  String get title => 'Coupons';

  @override
  String get initialRoute => couponsRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeCouponsRepository();
    _cubit = CouponsCubit(
        repository: _repository, eventBus: context.eventBus);
  }

  /// Entry point for hosts: remembers the signed-in user and loads their
  /// wallet.
  void loadFor(String userId) => _cubit.loadFor(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
        couponsRoute: (context) => BlocProvider.value(
              value: _cubit,
              child: CouponsScreen(config: config),
            ),
      };
}
