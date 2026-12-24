/// Support chat feature module (design restaurant/ro4): a conversation
/// with the restaurant's support agent, quick replies, and a canned first
/// response from the server. Compose by mounting `SupportFeature`; other
/// features learn about sent messages through `SupportMessageSent` on the
/// event bus — never by import (rule 11).
library;

export 'src/support_config.dart';
export 'src/support_events.dart';
export 'src/support_feature.dart';
export 'src/support_strings.dart';
export 'src/domain/entities/support_message.dart';
export 'src/domain/repositories/support_repository.dart';
export 'src/data/dto/support_dto.dart';
export 'src/data/repositories/fake_support_repository.dart';
export 'src/data/repositories/spring_boot_support_repository.dart';
export 'src/presentation/cubit/support_cubit.dart';
export 'src/presentation/screens/support_screen.dart';
