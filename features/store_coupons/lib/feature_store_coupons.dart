/// Store coupons feature module (design store/so2): the الكوبونات wallet
/// — متاحة ليك cards with استخدام, and the اتستخدمتها قبل كده history.
/// Compose by mounting `StoreCouponsFeature`; a used coupon leaves as
/// `StoreCouponUsed` on the event bus — never by import (rule 11).
library;

export 'src/store_coupons_config.dart';
export 'src/store_coupons_events.dart';
export 'src/store_coupons_feature.dart';
export 'src/store_coupons_strings.dart';
export 'src/domain/entities/store_coupon.dart';
export 'src/domain/repositories/store_coupons_repository.dart';
export 'src/data/dto/store_coupon_dto.dart';
export 'src/data/repositories/fake_store_coupons_repository.dart';
export 'src/data/repositories/spring_boot_store_coupons_repository.dart';
export 'src/presentation/cubit/store_coupons_cubit.dart';
export 'src/presentation/screens/store_coupons_screen.dart';
