import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_orders_config.dart';
import 'domain/entities/store_order.dart';
import 'domain/repositories/store_orders_repository.dart';
import 'data/repositories/fake_store_orders_repository.dart';
import 'presentation/cubit/store_orders_cubit.dart';
import 'presentation/screens/store_orders_screen.dart';
import 'presentation/screens/store_tracking_screen.dart';

/// The `store_orders` feature module: the store template's orders list
/// (design store/s11) and live tracking timeline (store/s12), ready to
/// drop into any host app.
///
/// Inject [SpringBootStoreOrdersRepository] to run against the platform
/// backend; the default [FakeStoreOrdersRepository] keeps the feature
/// fully usable offline. Opening a timeline leaves as
/// StoreOrderTrackingViewed on the bus — never by import (rule 11).
final class StoreOrdersFeature extends FeatureModule {
  StoreOrdersFeature({
    StoreOrdersRepository? repository,
    this.config = const StoreOrdersConfig(),
    this.userId = 'guest-user',
    this.onPrescriptionTap,
  }) : _repositoryOverride = repository;

  static const String homeRoute = '/store-orders';
  static const String trackingRoute = '/store-orders/tracking';

  /// The mounted configuration; defaults match module.yaml.
  final StoreOrdersConfig config;

  /// Host hook: the order whose prescription button was pressed. The
  /// prescription screen lives in another feature, so the host opens it;
  /// leaving this null keeps the button off every card. The host sets it
  /// after [init] when its navigator is the one in the widget tree.
  void Function(StoreOrder order)? onPrescriptionTap;

  /// The account whose orders load; hosts pass the signed-in user's id.
  /// The signed-in user; updated by [loadFor] so routes built later use it.
  String userId;

  final StoreOrdersRepository? _repositoryOverride;
  late final StoreOrdersRepository _repository;
  late final StoreOrdersCubit _cubit;

  /// The live cubit, available after [init].
  StoreOrdersCubit get cubit => _cubit;

  @override
  String get id => 'store_orders';

  @override
  String get title => 'Store Orders';

  @override
  String get initialRoute => homeRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeStoreOrdersRepository();
    _cubit = StoreOrdersCubit(
      repository: _repository,
      eventBus: context.eventBus,
      prescriptionPicker: config.prescriptionPicker,
    );
  }

  /// Entry point for hosts: loads the orders list.
  void loadFor(String userId) {
    this.userId = userId;
    _cubit.loadFor(userId);
  }

  @override
  Map<String, WidgetBuilder> get routes => {
    homeRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: StoreOrdersScreen(
        userId: userId,
        showCanceledTab: config.showCanceledTab,
        onPrescriptionTap: onPrescriptionTap,
        onOrderTap: (number) {
          _cubit.openTracking(userId, number);
          Navigator.of(context).pushNamed(trackingRoute);
        },
      ),
    ),
    trackingRoute: (context) =>
        BlocProvider.value(value: _cubit, child: const StoreTrackingScreen()),
  };
}
