/// Store support feature module (design store/so3): the الدعم الفني chat
/// with ريهام من دعم ستايل هب — the SO-2841 thread, quick-reply chips
/// and a composer. Compose by mounting `StoreSupportFeature`; a sent
/// message leaves as `StoreSupportMessageSent` on the event bus — never
/// by import (rule 11).
library;

export 'src/store_support_config.dart';
export 'src/store_support_events.dart';
export 'src/store_support_feature.dart';
export 'src/store_support_strings.dart';
export 'src/domain/entities/store_support_message.dart';
export 'src/domain/repositories/store_support_repository.dart';
export 'src/data/dto/store_support_dto.dart';
export 'src/data/repositories/fake_store_support_repository.dart';
export 'src/data/repositories/spring_boot_store_support_repository.dart';
export 'src/presentation/cubit/store_support_cubit.dart';
export 'src/presentation/screens/store_support_screen.dart';
