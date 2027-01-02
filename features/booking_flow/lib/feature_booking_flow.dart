/// The `booking_flow` feature module (designs b4-b6): calendar, slot
/// picker and confirmation for the booking template.
library;

export 'src/booking_flow_strings.dart';
export 'src/booking_flow_config.dart';
export 'src/booking_flow_events.dart';
export 'src/booking_flow_feature.dart';
export 'src/domain/customer_phone.dart';
export 'src/domain/entities/booking_availability.dart';
export 'src/domain/entities/booking_settings.dart';
export 'src/domain/entities/confirmed_booking.dart';
export 'src/domain/repositories/booking_flow_repository.dart';
export 'src/data/repositories/fake_booking_flow_repository.dart';
export 'src/data/repositories/spring_boot_booking_flow_repository.dart';
export 'src/presentation/cubit/booking_flow_cubit.dart';
export 'src/presentation/screens/booking_slots_screen.dart';
export 'src/presentation/screens/booking_confirm_screen.dart';
export 'src/presentation/widgets/flow_format.dart';
export 'src/presentation/widgets/week_strip.dart';
