/// The `booking_payment` feature module: the appointment deposit, paid
/// online through the owner's Paymob setup.
library;

export 'src/booking_payment_strings.dart';
export 'src/booking_payment_config.dart';
export 'src/booking_payment_events.dart';
export 'src/booking_payment_feature.dart';
export 'src/domain/entities/deposit_intent.dart';
export 'src/domain/repositories/booking_payment_repository.dart';
export 'src/data/repositories/fake_booking_payment_repository.dart';
export 'src/data/repositories/spring_boot_booking_payment_repository.dart';
export 'src/presentation/cubit/booking_payment_cubit.dart';
export 'src/presentation/screens/booking_payment_screen.dart';
