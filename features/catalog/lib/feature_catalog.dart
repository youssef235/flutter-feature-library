/// The catalog feature: restaurant/store menu browsing + dish
/// customization (design restaurant/r2-menu, r3-dish).
library;

export 'src/catalog_config.dart';
export 'src/catalog_events.dart';
export 'src/catalog_feature.dart';
export 'src/catalog_strings.dart';
export 'src/domain/entities/dish_selection.dart';
export 'src/domain/entities/menu.dart';
export 'src/domain/repositories/catalog_repository.dart';
export 'src/data/repositories/fake_catalog_repository.dart';
export 'src/data/repositories/spring_boot_catalog_repository.dart';
export 'src/presentation/cubit/catalog_cubit.dart';
export 'src/presentation/cubit/catalog_state.dart';
export 'src/presentation/screens/menu_screen.dart';
export 'src/presentation/screens/dish_detail_screen.dart';
