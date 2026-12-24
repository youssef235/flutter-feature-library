/// The orders feature: checkout, confirmation and order history
/// (design restaurant/r6-checkout, r9-confirm, r12-orders).
library;

export 'src/orders_strings.dart';
export 'src/orders_config.dart';
export 'src/orders_events.dart';
export 'src/orders_feature.dart';
export 'src/domain/entities/checkout.dart';
export 'src/domain/entities/order.dart';
export 'src/domain/repositories/orders_repository.dart';
export 'src/data/repositories/fake_orders_repository.dart';
export 'src/data/repositories/spring_boot_orders_repository.dart';
export 'src/presentation/cubit/orders_cubit.dart';
export 'src/presentation/cubit/orders_state.dart';
export 'src/presentation/screens/checkout_screen.dart';
export 'src/presentation/screens/order_confirm_screen.dart';
export 'src/presentation/screens/order_detail_screen.dart';
export 'src/presentation/screens/order_tracking_screen.dart';
export 'src/presentation/screens/orders_screen.dart';
