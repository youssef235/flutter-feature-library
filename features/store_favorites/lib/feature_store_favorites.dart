/// Store favorites feature module (design store/so1): the المفضلة grid
/// of favorite products with heart-to-remove. Compose by mounting
/// `StoreFavoritesFeature`; a card tap leaves as
/// `StoreFavoriteProductOpened` on the event bus — never by import
/// (rule 11).
library;

export 'src/store_favorites_config.dart';
export 'src/store_favorites_events.dart';
export 'src/store_favorites_feature.dart';
export 'src/domain/entities/store_favorite.dart';
export 'src/store_favorites_strings.dart';
export 'src/domain/repositories/store_favorites_repository.dart';
export 'src/data/dto/store_favorite_dto.dart';
export 'src/data/repositories/fake_store_favorites_repository.dart';
export 'src/data/repositories/spring_boot_store_favorites_repository.dart';
export 'src/presentation/cubit/store_favorites_cubit.dart';
export 'src/presentation/screens/store_favorites_screen.dart';
