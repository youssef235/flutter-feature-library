/// Store cart and checkout feature module (designs store/s6-s7): the cart
/// with free-shipping progress, steppers, promo affordance and summary,
/// and the checkout with address, shipping options, payment and the
/// تأكيد الطلب confirm. Compose by mounting `StoreCartFeature`; catalog
/// add-to-cart arrives through the host and placed orders leave as
/// `StoreOrderPlaced` on the event bus — never by import (rule 11).
library;

export 'src/store_cart_config.dart';
export 'src/store_cart_strings.dart';
export 'src/store_cart_events.dart';
export 'src/store_cart_feature.dart';
export 'src/domain/entities/store_cart.dart';
export 'src/domain/repositories/store_cart_repository.dart';
export 'src/data/dto/store_cart_dto.dart';
export 'src/data/repositories/fake_store_cart_repository.dart';
export 'src/data/repositories/spring_boot_store_cart_repository.dart';
export 'src/presentation/cubit/store_cart_cubit.dart';
export 'src/presentation/screens/store_cart_screen.dart';
export 'src/presentation/screens/store_checkout_screen.dart';
