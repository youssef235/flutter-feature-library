/// Booking catalog feature module (designs bookings/b1-b3): the home
/// (specialties, featured specialists, nearby venues, promo), the
/// service detail with packages, and the specialist profile. Compose by
/// mounting `BookingCatalogFeature`; booking steps leave as events on
/// the bus — never by import (rule 11).
library;

export 'src/booking_catalog_strings.dart';
export 'src/booking_catalog_config.dart';
export 'src/booking_catalog_events.dart';
export 'src/booking_catalog_feature.dart';
export 'src/domain/entities/booking_home.dart';
export 'src/domain/entities/booking_service_detail.dart';
export 'src/domain/entities/booking_specialist.dart';
export 'src/domain/entities/booking_specialty.dart';
export 'src/domain/entities/booking_venue.dart';
export 'src/domain/entities/booking_venue_detail.dart';
export 'src/domain/repositories/booking_catalog_repository.dart';
export 'src/data/dto/booking_catalog_dto.dart';
export 'src/data/repositories/fake_booking_catalog_repository.dart';
export 'src/data/repositories/spring_boot_booking_catalog_repository.dart';
export 'src/presentation/cubit/booking_catalog_cubit.dart';
export 'src/presentation/screens/booking_home_screen.dart';
export 'src/presentation/screens/booking_service_screen.dart';
export 'src/presentation/screens/booking_specialist_screen.dart';
export 'src/presentation/screens/booking_venue_screen.dart';
