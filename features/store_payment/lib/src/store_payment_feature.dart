import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_payment_config.dart';
import 'domain/repositories/store_payment_repository.dart';
import 'data/repositories/fake_store_payment_repository.dart';
import 'presentation/cubit/store_payment_cubit.dart';
import 'presentation/screens/store_payment_screen.dart';

/// The `store_payment` feature module: the store template's payment
/// screen (design store/s9), ready to drop into any host app.
///
/// Inject [SpringBootStorePaymentRepository] to run against the platform
/// backend; the default [FakeStorePaymentRepository] keeps the feature
/// fully usable offline. The confirmed choice leaves as
/// StorePaymentCompleted on the bus — never by import (rule 11).
final class StorePaymentFeature extends FeatureModule {
  StorePaymentFeature({
    StorePaymentRepository? repository,
    this.config = const StorePaymentConfig(),
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/store-payment';

  /// The mounted configuration; defaults match module.yaml.
  final StorePaymentConfig config;

  final StorePaymentRepository? _repositoryOverride;
  late final StorePaymentRepository _repository;
  /// Set by the host: places the store order the payment settles and returns
  /// its order number. The intent's amount comes from that order.
  Future<String?> Function()? orderCreator;

  late final StorePaymentCubit _cubit;

  /// The live cubit, available after [init].
  StorePaymentCubit get cubit => _cubit;

  @override
  String get id => 'store_payment';

  @override
  String get title => 'Store Payment';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeStorePaymentRepository();
    _cubit = StorePaymentCubit(
      repository: _repository,
      eventBus: context.eventBus,
      // Read lazily: the host wires the order step after the features build.
      createOrder: () async => orderCreator?.call(),
    );
  }

  /// Entry point for hosts: loads methods and sets the total to pay.
  void loadFor(String userId, {required double total}) =>
      _cubit.loadFor(userId, total: total);

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: StorePaymentScreen(
        installmentsEnabled: config.installmentsEnabled,
      ),
    ),
  };
}
