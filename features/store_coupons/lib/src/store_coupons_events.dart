import 'package:app_core/app_core.dart';

/// Emitted when the user taps استخدام on an available coupon (design
/// so2). A checkout feature picks it up to apply the code; this feature
/// never imports checkout (rule 11).
final class StoreCouponUsed extends AppEvent {
  const StoreCouponUsed({required this.code, required this.title});

  /// e.g. "SEASON30".
  final String code;

  /// e.g. "٣٠٪ خصم".
  final String title;
}
