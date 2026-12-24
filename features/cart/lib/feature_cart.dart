/// The cart feature: the user's cart with customization merging, coupons
/// and totals (design restaurant/r5-cart).
library;

export 'src/cart_config.dart';
export 'src/cart_events.dart';
export 'src/cart_feature.dart';
export 'src/cart_strings.dart';
export 'src/domain/entities/cart.dart';
export 'src/domain/repositories/cart_repository.dart';
export 'src/data/repositories/fake_cart_repository.dart';
export 'src/data/repositories/spring_boot_cart_repository.dart';
export 'src/presentation/cubit/cart_cubit.dart';
export 'src/presentation/cubit/cart_state.dart';
export 'src/presentation/screens/cart_screen.dart';
export 'src/presentation/widgets/menu_cart_entry.dart';
