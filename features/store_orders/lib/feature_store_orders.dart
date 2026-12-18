/// Store orders feature module (designs store/s11 + s12): the طلباتي
/// list with tabs (الكل / قيد التوصيل / اتسلمت / ملغية) and the live
/// tracking timeline (courier, tracking number, steps, totals). Compose
/// by mounting `StoreOrdersFeature`; opening a timeline leaves as
/// `StoreOrderTrackingViewed` on the event bus — never by import
/// (rule 11).
library;

export 'src/store_orders_config.dart';
export 'src/store_orders_events.dart';
export 'src/store_orders_feature.dart';
export 'src/domain/entities/store_order.dart';
export 'src/domain/prescription_picker.dart';
export 'src/domain/repositories/store_orders_repository.dart';
export 'src/data/dto/store_order_dto.dart';
export 'src/data/repositories/fake_store_orders_repository.dart';
export 'src/data/repositories/spring_boot_store_orders_repository.dart';
export 'src/presentation/cubit/store_orders_cubit.dart';
export 'src/presentation/screens/store_orders_screen.dart';
export 'src/presentation/screens/store_tracking_screen.dart';
export 'src/presentation/screens/store_order_confirmed_screen.dart';
