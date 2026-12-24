/// Store payment feature module (design store/s9): payment methods
/// (masked card, e-wallet), cash on delivery, installment plans with
/// 3/6/12-month chips, and the ادفع confirm. Compose by mounting
/// `StorePaymentFeature`; the confirmed choice leaves as
/// `StorePaymentCompleted` on the event bus — never by import (rule 11).
library;

export 'src/store_payment_strings.dart';
export 'src/store_payment_config.dart';
export 'src/store_payment_events.dart';
export 'src/store_payment_feature.dart';
export 'src/domain/entities/payment_intent.dart';
export 'src/domain/entities/store_payment.dart';
export 'src/domain/repositories/store_payment_repository.dart';
export 'src/data/dto/payment_intent_dto.dart';
export 'src/data/dto/store_payment_dto.dart';
export 'src/data/repositories/fake_store_payment_repository.dart';
export 'src/data/repositories/spring_boot_store_payment_repository.dart';
export 'src/presentation/cubit/store_payment_cubit.dart';
export 'src/presentation/screens/store_payment_screen.dart';
export 'src/presentation/widgets/payment_status_panel.dart';
