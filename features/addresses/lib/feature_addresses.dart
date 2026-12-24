/// Saved addresses feature module (design restaurant/ro1): list, add,
/// edit, delete and manage the default address. Compose by mounting
/// `AddressesFeature`; other features learn about default changes through
/// `DefaultAddressChanged` on the event bus — never by import (rule 11).
library;

export 'src/addresses_config.dart';
export 'src/addresses_events.dart';
export 'src/addresses_feature.dart';
export 'src/addresses_strings.dart';
export 'src/domain/entities/saved_address.dart';
export 'src/domain/repositories/addresses_repository.dart';
export 'src/data/dto/address_dto.dart';
export 'src/data/repositories/fake_addresses_repository.dart';
export 'src/data/repositories/spring_boot_addresses_repository.dart';
export 'src/presentation/cubit/addresses_cubit.dart';
export 'src/presentation/screens/addresses_screen.dart';
