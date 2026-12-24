import '../../store_payment_strings.dart';
import 'package:app_core/app_core.dart';

import '../../domain/entities/payment_intent.dart';
import '../../domain/entities/store_payment.dart';
import '../../domain/repositories/store_payment_repository.dart';
import '../dto/payment_intent_dto.dart';
import '../dto/store_payment_dto.dart';

/// Payments repository against the platform backend
/// (`/api/v1/payments/...`).
final class SpringBootStorePaymentRepository implements StorePaymentRepository {
  const SpringBootStorePaymentRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  StorePaymentException _failure(ApiException e) => switch (e.statusCode) {
    404 => StorePaymentException(
      'not_found',
      StorePaymentStrings.forAppLanguage.notFound,
    ),
    400 => StorePaymentException('invalid', e.message),
    _ => StorePaymentException('server', e.message),
  };

  @override
  Future<bool> cardOnline(String userId) async {
    try {
      final json = await _apiClient.getJson(
        'payments/${Uri.encodeComponent(userId)}/config',
      );
      return json['cardOnline'] == true;
    } on ApiException {
      // An unreadable answer is not permission to offer a card the app
      // cannot charge: the option stays hidden.
      return false;
    }
  }

  @override
  Future<List<StorePaymentMethod>> methods(String userId) async {
    try {
      final json = await _apiClient.getJson(
        'payments/${Uri.encodeComponent(userId)}/methods',
      );
      return (json['methods'] as List<dynamic>? ?? const [])
          .map(
            (e) => StorePaymentMethodDto.fromJson(
              e as Map<String, dynamic>,
            ).method,
          )
          .toList(growable: false);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StorePaymentMethod> addCard(
    String userId, {
    required String brand,
    required String last4,
    required String expiry,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'payments/${Uri.encodeComponent(userId)}/methods',
        body: {
          'kind': 'CARD',
          'brand': brand,
          'last4': last4,
          'expiry': expiry,
        },
      );
      return StorePaymentMethodDto.fromJson(json).method;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StorePaymentMethod> addWallet(
    String userId, {
    required String brand,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'payments/${Uri.encodeComponent(userId)}/methods',
        body: {'kind': 'WALLET', 'brand': brand},
      );
      return StorePaymentMethodDto.fromJson(json).method;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> remove(String userId, int methodId) async {
    try {
      await _apiClient.deleteJson(
        'payments/${Uri.encodeComponent(userId)}/methods/$methodId',
      );
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  /// The contract's payment codes; anything else keeps the server message.
  StorePaymentException _intentFailure(ApiException e) => switch (e.code) {
    // The gateway's own refusals: the customer paid nothing, and the screen has
    // to say so in words they understand instead of "the server failed".
    'PROVIDER_REFUSED' => StorePaymentException(
      'provider_refused',
      StorePaymentStrings.forAppLanguage.gatewayDeclined,
    ),
    'PROVIDER_BAD_RESPONSE' => StorePaymentException(
      'provider_bad_response',
      StorePaymentStrings.forAppLanguage.gatewayUnexpected,
    ),
    'PROVIDER_UNREACHABLE' => StorePaymentException(
      'provider_unreachable',
      StorePaymentStrings.forAppLanguage.gatewayUnreachable,
    ),
    'ORDER_NOT_FOUND' => StorePaymentException(
      'order_not_found',
      StorePaymentStrings.forAppLanguage.orderNotOnServer,
    ),
    'AMOUNT_INVALID' => StorePaymentException(
      'amount_invalid',
      StorePaymentStrings.forAppLanguage.amountOutOfRange,
    ),
    'CURRENCY_INVALID' => StorePaymentException(
      'currency_invalid',
      StorePaymentStrings.forAppLanguage.currencyThree,
    ),
    'DESCRIPTION_TOO_LONG' => StorePaymentException(
      'description_too_long',
      StorePaymentStrings.forAppLanguage.descriptionTooLong,
    ),
    'INTENT_NOT_FOUND' => StorePaymentException(
      'intent_not_found',
      StorePaymentStrings.forAppLanguage.intentNotFound,
    ),
    _ => _failure(e),
  };

  @override
  Future<PaymentIntent> createIntent(
    String userId, {
    required String orderNumber,
    int? amountMinor,
    String? description,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'payments/${Uri.encodeComponent(userId)}/intents',
        // The amount comes from the order on the server: never sent here.
        body: {
          'orderNumber': orderNumber,
          if (description != null) 'description': description,
        },
      );
      return PaymentIntentDto.fromJson(json).intent;
    } on ApiException catch (e) {
      // A missing intent endpoint (404 without a payment code) means the
      // platform does not serve payments yet; say that, not "not found".
      if (e.statusCode == 404 && e.code != 'INTENT_NOT_FOUND') {
        throw StorePaymentException(
          'payment_unavailable',
          StorePaymentStrings.forAppLanguage.paymentServiceDown,
        );
      }
      throw _intentFailure(e);
    }
  }

  @override
  Future<PaymentIntent> intent(String userId, String intentId) async {
    try {
      final json = await _apiClient.getJson(
        'payments/${Uri.encodeComponent(userId)}/intents/'
        '${Uri.encodeComponent(intentId)}',
      );
      return PaymentIntentDto.fromJson(json).intent;
    } on ApiException catch (e) {
      throw _intentFailure(e);
    }
  }

  @override
  Future<List<InstallmentPlan>> installments(double total) async {
    try {
      final json = await _apiClient.getJson(
        'payments/installments?total=${total.round()}',
      );
      return (json['plans'] as List<dynamic>? ?? const [])
          .map(
            (e) => InstallmentPlanDto.fromJson(e as Map<String, dynamic>).plan,
          )
          .toList(growable: false);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
