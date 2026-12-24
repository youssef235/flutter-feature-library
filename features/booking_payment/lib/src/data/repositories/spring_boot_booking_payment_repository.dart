import '../../booking_payment_strings.dart';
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

  /// The backend's own reasons, kept as codes so the screen can act on them:
  /// 404 BOOKING_NOT_FOUND, 422 REFERENCE_AMBIGUOUS (an order number was sent
  /// too), 422 AMOUNT_INVALID (a booking whose deposit is zero - the gateway
  /// must not open at all).
  BookingPaymentException _failure(ApiException e) {
    final code = e.code;
    if (e.statusCode == 404 || code == 'BOOKING_NOT_FOUND') {
      return BookingPaymentException(
        'booking_not_found',
        BookingPaymentStrings.forAppLanguage.notFound,
      );
    }
    if (code == 'AMOUNT_INVALID') {
      return BookingPaymentException(
        'amount_invalid',
        BookingPaymentStrings.forAppLanguage.noDeposit,
      );
    }
    if (code == 'REFERENCE_AMBIGUOUS') {
      return BookingPaymentException(
        'reference_ambiguous',
        BookingPaymentStrings.forAppLanguage.multiRef,
      );
    }
    if (e.statusCode == 403) {
      return BookingPaymentException(
        'forbidden',
        BookingPaymentStrings.forAppLanguage.forbidden,
      );
    }
    return BookingPaymentException('server', e.message);
  }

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
