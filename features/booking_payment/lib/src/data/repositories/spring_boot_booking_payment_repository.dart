import 'package:app_core/app_core.dart';

import '../../domain/entities/deposit_intent.dart';
import '../../domain/repositories/booking_payment_repository.dart';

/// The live deposit: the platform backend creates the intent from the booking
/// and reads its state back.
final class SpringBootBookingPaymentRepository
    implements BookingPaymentRepository {
  const SpringBootBookingPaymentRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  BookingPaymentException _failure(ApiException e) => switch (e.statusCode) {
    404 => const BookingPaymentException('not_found', 'الحجز مش موجود'),
    403 => const BookingPaymentException('forbidden', 'مش مسموح بالدفع ده'),
    _ => BookingPaymentException('server', e.message),
  };

  @override
  Future<DepositIntent> createDepositIntent(
    String userId, {
    required String bookingNumber,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'payments/$userId/intents',
        body: {'bookingNumber': bookingNumber},
      );
      return _intent(json);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<DepositIntent> intent(String userId, String intentId) async {
    try {
      final json = await _apiClient.getJson(
        'payments/$userId/intents/$intentId',
      );
      return _intent(json);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  DepositIntent _intent(Map<String, dynamic> json) => DepositIntent(
    id: (json['id'] ?? '').toString(),
    amountMinor: (json['amountMinor'] as num?)?.round() ?? 0,
    currency: (json['currency'] ?? 'EGP').toString(),
    status: DepositIntentStatus.parse(json['status']),
    checkoutUrl: (json['checkoutUrl'] ?? '').toString(),
  );
}
