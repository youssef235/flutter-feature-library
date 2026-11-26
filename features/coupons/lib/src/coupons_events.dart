import 'package:app_core/app_core.dart';

/// Emitted when the user taps "استخدام" on an active coupon and the
/// server confirms. The host may forward it to checkout flows; the
/// coupons feature never imports orders or cart.
final class CouponUsed extends AppEvent {
  const CouponUsed({required this.code, required this.title});

  final String code;
  final String title;
}
