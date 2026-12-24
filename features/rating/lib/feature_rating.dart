/// The rating feature: order + courier rating with tags and tip
/// (design restaurant/r13).
library;

export 'src/rating_config.dart';
export 'src/rating_events.dart';
export 'src/rating_feature.dart';
export 'src/rating_strings.dart';
export 'src/domain/entities/order_rating.dart';
export 'src/domain/repositories/ratings_repository.dart';
export 'src/data/repositories/fake_ratings_repository.dart';
export 'src/data/repositories/spring_boot_ratings_repository.dart';
export 'src/presentation/cubit/rating_cubit.dart';
export 'src/presentation/cubit/rating_state.dart';
export 'src/presentation/screens/rating_screen.dart';
