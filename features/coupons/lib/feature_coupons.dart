/// Coupons feature module (design restaurant/ro2): the wallet of active
/// and used/expired coupons with a progress card. Compose by mounting
/// `CouponsFeature`; other features learn about used coupons through
/// `CouponUsed` on the event bus — never by import (rule 11).
library;

export 'src/coupons_config.dart';
export 'src/coupons_events.dart';
export 'src/coupons_feature.dart';
export 'src/coupons_strings.dart';
export 'src/domain/entities/coupon.dart';
export 'src/domain/repositories/coupons_repository.dart';
export 'src/data/dto/coupon_dto.dart';
export 'src/data/repositories/fake_coupons_repository.dart';
export 'src/data/repositories/spring_boot_coupons_repository.dart';
export 'src/presentation/cubit/coupons_cubit.dart';
export 'src/presentation/screens/coupons_screen.dart';
