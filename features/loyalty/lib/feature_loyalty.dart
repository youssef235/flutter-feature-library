/// Loyalty points feature module (design restaurant/ro3): balance, tiers,
/// reward redemption and history. Compose by mounting `LoyaltyFeature`;
/// other features learn about redemptions through `LoyaltyRewardRedeemed`
/// on the event bus — never by import (rule 11).
library;

export 'src/loyalty_config.dart';
export 'src/loyalty_events.dart';
export 'src/loyalty_feature.dart';
export 'src/loyalty_strings.dart';
export 'src/domain/entities/loyalty_account.dart';
export 'src/domain/repositories/loyalty_repository.dart';
export 'src/data/dto/loyalty_dto.dart';
export 'src/data/repositories/fake_loyalty_repository.dart';
export 'src/data/repositories/spring_boot_loyalty_repository.dart';
export 'src/presentation/cubit/loyalty_cubit.dart';
export 'src/presentation/screens/loyalty_screen.dart';
