import '../../domain/entities/store_payment.dart';

/// DTOs for `/api/v1/payments/...` payloads (camelCase on the wire).
final class StorePaymentMethodDto {
  const StorePaymentMethodDto(this.method);

  final StorePaymentMethod method;

  factory StorePaymentMethodDto.fromJson(Map<String, dynamic> json) =>
      StorePaymentMethodDto(
        StorePaymentMethod(
          id: (json['id'] as num).toInt(),
          kind: StorePaymentKind.parse(json['kind'] as String?),
          brand: json['brand'] as String? ?? '',
          last4: json['last4'] as String?,
          expiry: json['expiry'] as String?,
        ),
      );
}

final class InstallmentPlanDto {
  const InstallmentPlanDto(this.plan);

  final InstallmentPlan plan;

  factory InstallmentPlanDto.fromJson(Map<String, dynamic> json) =>
      InstallmentPlanDto(
        InstallmentPlan(
          months: (json['months'] as num? ?? 0).toInt(),
          monthlyAmount: (json['monthlyAmount'] as num).toDouble(),
          totalAmount: (json['totalAmount'] as num).toDouble(),
        ),
      );
}
