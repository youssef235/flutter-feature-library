/// The favorites feature: the user's favorite dishes with add-to-cart
/// (design restaurant/r14).
library;

export 'src/favorites_config.dart';
export 'src/favorites_events.dart';
export 'src/favorites_feature.dart';
export 'src/favorites_strings.dart';
export 'src/domain/entities/favorite_item.dart';
export 'src/domain/repositories/favorites_repository.dart';
export 'src/data/repositories/fake_favorites_repository.dart';
export 'src/data/repositories/spring_boot_favorites_repository.dart';
export 'src/presentation/cubit/favorites_cubit.dart';
export 'src/presentation/cubit/favorites_state.dart';
export 'src/presentation/screens/favorites_screen.dart';
