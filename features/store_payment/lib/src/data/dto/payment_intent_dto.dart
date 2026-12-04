import '../../domain/entities/payment_intent.dart';

/// DTO for `/api/v1/payments/{userId}/intents` replies (camelCase on the
/// wire, per docs/payments-notifications-api.ar.md).
final class PaymentIntentDto {
  const PaymentIntentDto(this.intent);

  final PaymentIntent intent;

  factory PaymentIntentDto.fromJson(Map<String, dynamic> json) =>
      PaymentIntentDto(
        PaymentIntent(
          id: json['id'] as String,
          amountMinor: (json['amountMinor'] as num).toInt(),
          currency: (json['currency'] as String? ?? 'EGP').toUpperCase(),
          status: PaymentIntentStatus.parse(json['status']),
          checkoutUrl: json['checkoutUrl'] as String? ?? '',
        ),
      );
}
