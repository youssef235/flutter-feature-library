import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_coupons_config.dart';
import 'domain/repositories/store_coupons_repository.dart';
import 'data/repositories/fake_store_coupons_repository.dart';
import 'presentation/cubit/store_coupons_cubit.dart';
import 'presentation/screens/store_coupons_screen.dart';

/// The `store_coupons` feature module: the store template's coupon
/// wallet (design store/so2), ready to drop into any host app.
///
/// Inject [SpringBootStoreCouponsRepository] to run against the
/// platform backend; the default [FakeStoreCouponsRepository] keeps the
/// feature fully usable offline. A used coupon leaves as
/// StoreCouponUsed on the bus — never by import (rule 11).
final class StoreCouponsFeature extends FeatureModule {
  StoreCouponsFeature({
    StoreCouponsRepository? repository,
    this.config = const StoreCouponsConfig(),
    this.userId = 'guest-user',
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/store-coupons';

  /// The mounted configuration; defaults match module.yaml.
  final StoreCouponsConfig config;

  /// The account whose wallet loads; hosts pass the signed-in user's id.
  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  final StoreCouponsRepository? _repositoryOverride;
  late final StoreCouponsRepository _repository;
  late final StoreCouponsCubit _cubit;

  /// The live cubit, available after [init].
  StoreCouponsCubit get cubit => _cubit;

  @override
  String get id => 'store_coupons';

  @override
  String get title => 'Store Coupons';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeStoreCouponsRepository();
    _cubit = StoreCouponsCubit(
      repository: _repository,
      eventBus: context.eventBus,
    );
  }

  /// Entry point for hosts: loads the wallet.
  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: StoreCouponsScreen(
        userId: userId,
        historyEnabled: config.historyEnabled,
      ),
    ),
  };
}
