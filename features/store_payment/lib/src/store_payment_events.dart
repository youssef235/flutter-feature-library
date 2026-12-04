import 'package:app_core/app_core.dart';

/// Emitted when the s9 ادفع button confirms a payment choice. The host
/// or a checkout/orders feature picks it up; this feature never imports
/// them (rule 11).
final class StorePaymentCompleted extends AppEvent {
  const StorePaymentCompleted({
    required this.methodLabel,
    required this.total,
    this.installmentMonths,
    this.monthlyAmount,
  });

  /// e.g. "البطاقة المنتهية بـ ٤٢١٠" / "الدفع عند الاستلام".
  final String methodLabel;
  final double total;

  /// Set when the تقسيط option was chosen.
  final int? installmentMonths;
  final double? monthlyAmount;
}

/// Emitted after the backend creates a payment intent: the host opens
/// [checkoutUrl] in the browser or a web view. The app never waits for the
/// gateway's webhook — it reads the intent's state instead.
final class PaymentCheckoutRequested extends AppEvent {
  const PaymentCheckoutRequested(this.checkoutUrl, this.intentId);

  final String checkoutUrl;
  final String intentId;
}
