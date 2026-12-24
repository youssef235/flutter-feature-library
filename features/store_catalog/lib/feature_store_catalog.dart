/// Store catalog feature module (designs store/s1-s5): the store home with
/// offer banner, category chips and flash sale, the categories directory,
/// a sorted product listing, and the product detail with size/color
/// selection. Compose by mounting `StoreCatalogFeature`; other features
/// learn about add-to-cart intent through `StoreProductAddedToCart` on the
/// event bus — never by import (rule 11).
library;

export 'src/store_catalog_config.dart';
export 'src/store_catalog_events.dart';
export 'src/store_catalog_feature.dart';
export 'src/domain/entities/store_product.dart';
export 'src/domain/entities/store_review.dart';
export 'src/domain/repositories/store_catalog_repository.dart';
export 'src/data/dto/store_dto.dart';
export 'src/data/repositories/fake_store_catalog_repository.dart';
export 'src/data/repositories/spring_boot_store_catalog_repository.dart';
export 'src/presentation/cubit/store_catalog_cubit.dart';
export 'src/presentation/cubit/store_reviews_cubit.dart';
export 'src/presentation/screens/store_home_screen.dart';
export 'src/presentation/screens/store_categories_screen.dart';
export 'src/presentation/screens/store_listing_screen.dart';
export 'src/presentation/screens/store_product_screen.dart';
export 'src/presentation/screens/store_reviews_screen.dart';
export 'src/presentation/screens/store_search_screen.dart';
export 'src/presentation/widgets/store_format.dart';
export 'src/store_catalog_strings.dart';
