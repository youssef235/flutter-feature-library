import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'domain/repositories/orders_repository.dart';
import 'data/repositories/fake_orders_repository.dart';
import 'orders_config.dart';
import 'orders_events.dart';
import 'domain/entities/checkout.dart';
import 'domain/entities/order.dart';
import 'presentation/cubit/orders_cubit.dart';
import 'presentation/screens/checkout_screen.dart';
import 'presentation/screens/order_confirm_screen.dart';
import 'presentation/screens/order_detail_screen.dart';
import 'presentation/screens/order_tracking_screen.dart';
import 'presentation/screens/orders_screen.dart';

/// The `orders` feature module: checkout, confirmation and order
/// history, ready to drop into any host app.
///
/// Inject [SpringBootOrdersRepository] to run against the platform
/// backend; the default [FakeOrdersRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [OrdersConfig] (rule 9), never by
/// editing feature code.
final class OrdersFeature extends FeatureModule {
  OrdersFeature({
    OrdersRepository? repository,
    this.config = const OrdersConfig(),
    this.changeAddressRoute,
    this.ratingRoute,
    this.isRated,
  }) : _repositoryOverride = repository;

  /// Route the host maps to the address book (rule 11: a route name, not an
  /// import). Null hides the change link.
  final String? changeAddressRoute;

  /// Route the host maps to its rating form (rule 11). Null hides the
  /// «قيم» action on a delivered order, so the button never appears dead.
  final String? ratingRoute;

  /// Host check for "this delivered order already has a rating". The orders
  /// feature never imports the rating feature: it asks and hides «قيم» when
  /// the answer is yes, so the same order is never rated twice.
  final Future<bool> Function(Order order)? isRated;

  static const String checkoutRoute = '/orders/checkout';
  static const String confirmRoute = '/orders/confirm';
  static const String ordersRoute = '/orders';
  static const String detailRoute = '/orders/detail';
  static const String trackingRoute = '/orders/tracking';

  /// The mounted configuration; defaults match module.yaml.
  final OrdersConfig config;

  final OrdersRepository? _repositoryOverride;
  late final OrdersRepository _repository;
  late final OrdersCubit _cubit;
  late final EventBus _eventBus;

  /// The live cubit, available after [init].
  OrdersCubit get cubit => _cubit;

  @override
  String get id => 'orders';

  @override
  String get title => 'Orders';

  @override
  String get initialRoute => ordersRoute;

  @override
  void init(FeatureContext context) {
    _repository = _repositoryOverride ?? FakeOrdersRepository.demo();
    _eventBus = context.eventBus;
    _cubit = OrdersCubit(repository: _repository, eventBus: _eventBus);
  }

  /// Entry point for hosts: loads the signed-in user's order history.
  Future<void> loadFor(String userId) => _cubit.loadFor(userId);

  /// Re-reads the history after something changed outside the feature (a
  /// rating was submitted), so the cards pick up the new state.
  Future<void> reload() async {
    final userId = _cubit.userId;
    if (userId != null) await _cubit.loadFor(userId);
  }

  /// Incoming contract: the host forwards the cart snapshot here when
  /// the cart feature emits its checkout event.
  void onCheckoutRequested(CheckoutCart cart) => _cubit.beginCheckout(cart);

  /// Incoming contract: the host forwards the user's default address.
  void onDeliveryAddressChanged(String? label) =>
      _cubit.setDeliveryAddress(label);

  @override
  Map<String, WidgetBuilder> get routes => {
    checkoutRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: Builder(
        builder: (context) => CheckoutScreen(
          config: config,
          onChangeAddress: changeAddressRoute == null
              ? null
              : () => Navigator.of(context).pushNamed(changeAddressRoute!),
        ),
      ),
    ),
    confirmRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: OrderConfirmScreen(
        onBackHome: () => ShellHome.backToHome(context, fallbackRoute: '/'),
      ),
    ),
    ordersRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: OrdersScreen(
        onOpenOrder: (order) {
          _cubit.selectOrder(order);
          Navigator.of(context).pushNamed(detailRoute);
        },
        isRated: isRated,
        onRate: ratingRoute == null
            ? null
            : (order) {
                // The rating screen reads the order from the host's own
                // wiring: the orders feature only says which order.
                _eventBus.emit(OrderRateRequested(order: order));
                Navigator.of(context).pushNamed(ratingRoute!);
              },
      ),
    ),
    detailRoute: (context) => BlocProvider.value(
      value: _cubit,
      child: OrderDetailScreen(
        onTrack: () => Navigator.of(context).pushNamed(trackingRoute),
      ),
    ),
    trackingRoute: (_) =>
        BlocProvider.value(value: _cubit, child: const OrderTrackingScreen()),
  };
}
