/// Admin dashboard feature module: manage the content of a generated app
/// (categories, products, dishes, specialties, specialists). Every icon,
/// image and name a generated app shows is edited here and read back from
/// the backend. Mount `AdminFeature`; it never imports another feature
/// (rule 11).
library;

export 'src/admin_config.dart';
export 'src/admin_strings.dart';
export 'src/admin_feature.dart';
export 'src/domain/entities/admin_collection.dart';
export 'src/domain/repositories/admin_repository.dart';
export 'src/data/repositories/fake_admin_repository.dart';
export 'src/data/repositories/spring_boot_admin_repository.dart';
export 'src/presentation/cubit/admin_cubit.dart';
export 'src/presentation/cubit/admin_form_cubit.dart';
export 'src/presentation/screens/admin_collections_screen.dart';
export 'src/presentation/screens/admin_records_screen.dart';
export 'src/presentation/screens/admin_form_screen.dart';
export 'src/store_admin/store_admin.dart';
export 'src/store_admin/fake_store_admin_repository.dart';
export 'src/store_admin/spring_boot_store_admin_repository.dart';
export 'src/store_admin/store_admin_cubit.dart';
export 'src/store_admin/store_admin_screen.dart';
export 'src/store_admin/store_admin_strings.dart';
